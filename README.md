# G-Scores

A Ruby on Rails web app for looking up and analysing the results of Vietnam's 2024 National High School Graduation Exam (about 1 million candidates).

## Features

- Look up a candidate's scores by their 8-digit registration number
- Score distribution per subject in four levels, with interactive charts
- Top 10 Group A students (Math, Physics, Chemistry)
- JSON API
- Safe, repeatable CSV import in batches

## Tech stack

Ruby 3.4, Rails 8.1, PostgreSQL 15, Hotwire (Turbo and Stimulus), Bootstrap 5, Chart.js, Alba, RSpec, Docker.

## Getting started

Download the 2024 exam score CSV and save it as `db/data/diem_thi_thpt_2024.csv` (git-ignored). Then:

```bash
docker compose up -d --build      # PostgreSQL and the app; runs db:prepare
docker compose exec web bin/rails "scores:import[db/data/diem_thi_thpt_2024.csv]"
```

Open http://localhost:3001. Set `WEB_PORT` or `DB_PORT` if a port is taken.

## Running tests

```bash
bundle exec rspec
bin/rubocop
bin/brakeman --no-pager
bin/ci                # all checks
```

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

## Documentation

- [docs/api.md](docs/api.md): endpoints, example response and score levels
- [docs/data.md](docs/data.md): dataset import and performance
- [docs/deployment.md](docs/deployment.md): environment variables, running without Docker, production image
