# G-Scores

A Ruby on Rails web application for looking up and analysing the results of Vietnam's 2024 National High School Graduation Exam.

## Features

- Look up a candidate's scores by their 8-digit registration number
- Score distribution statistics per subject, in four levels, with interactive charts
- Top 10 Group A students (Math, Physics, Chemistry)
- JSON API

## Tech stack

- Ruby 3.4.13, Ruby on Rails 8.1
- PostgreSQL 15
- Hotwire (Turbo + Stimulus) with import maps
- Bootstrap 5.3, Chart.js 4
- Solid Cache / Solid Queue / Solid Cable
- Alba for JSON serialization
- RSpec, FactoryBot, Shoulda Matchers
- Docker

## Getting started

### With Docker Compose

```bash
docker compose up -d --build      # starts PostgreSQL and the app, runs db:prepare
docker compose exec web bin/rails "scores:import[db/data/diem_thi_thpt_2024.csv]"
```

The app is available at http://localhost:3001. Override ports with `WEB_PORT` and `DB_PORT` if they are taken.

### Without Docker

Requirements: Ruby 3.4.13 and a running PostgreSQL server.

```bash
bundle install
export DATABASE_HOST=localhost DATABASE_PORT=5432 DATABASE_USERNAME=postgres DATABASE_PASSWORD=password
bin/rails db:prepare
bin/rails "scores:import[db/data/diem_thi_thpt_2024.csv]"
bin/rails server
```

### Configuration

| Variable | Default | Purpose |
| --- | --- | --- |
| `DATABASE_HOST` | `localhost` | PostgreSQL host |
| `DATABASE_PORT` | `5432` | PostgreSQL port |
| `DATABASE_USERNAME` | `postgres` | PostgreSQL user |
| `DATABASE_PASSWORD` | `password` | PostgreSQL password |
| `DATABASE_URL` | – | Production primary database URL (overrides the above) |
| `CSV_PATH` | `db/data/diem_thi_thpt_2024.csv` | Default dataset path for `db:seed` / `scores:import` |

## Dataset

The full dataset (about 1 million rows) is not committed. Download the 2024 exam score CSV and place it at `db/data/diem_thi_thpt_2024.csv`, which is git-ignored.

The importer accepts the dataset's original Vietnamese headers (`sbd, toan, ngu_van, ngoai_ngu, vat_li, hoa_hoc, sinh_hoc, lich_su, dia_li, gdcd, ma_ngoai_ngu`) as well as the English column names used by the app. It:

- inserts rows in batches with `upsert_all`, so re-running an import is safe;
- skips rows with an invalid registration number or a score outside 0–10;
- clears the cached statistics when it finishes.

```bash
bin/rails "scores:import[path/to/file.csv]"   # or: CSV_PATH=... bin/rails db:seed
```

## Score levels

| Level | Score |
| --- | --- |
| Excellent | ≥ 8 |
| Good | 6 – < 8 |
| Average | 4 – < 6 |
| Poor | < 4 |

## API

| Endpoint | Description |
| --- | --- |
| `GET /api/v1/students/:registration_number` | A candidate's scores and Group A average (`null` if a Group A subject is missing) |
| `GET /api/v1/reports/statistics` | Count and percentage per level for every subject |
| `GET /api/v1/reports/top_students` | Top 10 Group A students |

Example:

```bash
curl http://localhost:3001/api/v1/students/01000001
```

```json
{
  "registration_number": "01000001",
  "math": 8.4,
  "literature": 6.75,
  "foreign_language": 8.0,
  "physics": 6.0,
  "chemistry": 5.25,
  "biology": 5.0,
  "history": null,
  "geography": null,
  "civic_education": null,
  "foreign_language_code": "N1",
  "group_a_average": 6.55
}
```

Errors return `{ "error": "..." }`: status 400 for a malformed registration number, 404 when no candidate matches.

## Development

```bash
bundle exec rspec                 # test suite
bin/rubocop                       # lint
bin/brakeman --no-pager           # security scan
bin/importmap audit               # JS dependency audit
bin/ci                            # all of the above
```

## Performance

Statistics are computed in a single SQL query using `COUNT(*) FILTER (...)` and cached for 12 hours. The Group A ranking uses an expression index on `math + physics + chemistry`. Measured on 1 million rows:

| Operation | Time |
| --- | --- |
| Statistics, uncached | about 0.5 s |
| Statistics, cached | about 0 s |
| Top 10 Group A | about 10 ms |
| Full CSV import | about 2 min |

## Project structure

```
app/
├── controllers/          # Web controllers and api/v1 JSON controllers
├── javascript/controllers/  # Stimulus controllers (search validation, statistics chart)
├── models/student.rb     # Subjects, score levels, Group A logic
├── serializers/          # Alba JSON serializers
├── services/             # CsvImporterService, StatisticsService
└── views/
lib/tasks/scores.rake     # scores:import task
spec/                     # RSpec suite
```

## Deployment

`Dockerfile` builds a production image that runs Puma behind Thruster on port 80:

```bash
docker build -t g_scores .
docker run -d -p 80:80 -e SECRET_KEY_BASE=... -e DATABASE_URL=postgres://... g_scores
```

Production uses separate PostgreSQL databases for Solid Cache, Solid Queue and Solid Cable (`*_cache`, `*_queue`, `*_cable`). `bin/rails db:prepare` creates them on boot. A Kamal configuration template is available in `config/deploy.yml`.
