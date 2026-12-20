# Configuration and deployment

Environment variables, running without Docker, and the production image.

## Configuration

| Variable | Default | Purpose |
| --- | --- | --- |
| `DATABASE_HOST` | `localhost` | PostgreSQL host |
| `DATABASE_PORT` | `5432` | PostgreSQL port |
| `DATABASE_USERNAME` | `postgres` | PostgreSQL user |
| `DATABASE_PASSWORD` | `password` | PostgreSQL password |
| `DATABASE_URL` | – | Production primary database URL (overrides the above) |
| `CSV_PATH` | `db/data/diem_thi_thpt_2024.csv` | Default dataset path for `db:seed` / `scores:import` |

## Running without Docker

Requirements: Ruby 3.4.13 and a running PostgreSQL server.

```bash
bundle install
export DATABASE_HOST=localhost DATABASE_PORT=5432 DATABASE_USERNAME=postgres DATABASE_PASSWORD=password
bin/rails db:prepare
bin/rails "scores:import[db/data/diem_thi_thpt_2024.csv]"
bin/rails server
```

## Deployment

`Dockerfile` builds a production image that runs Puma behind Thruster on port 80:

```bash
docker build -t g_scores .
docker run -d -p 80:80 -e SECRET_KEY_BASE=... -e DATABASE_URL=postgres://... g_scores
```

Production uses separate PostgreSQL databases for Solid Cache, Solid Queue and Solid Cable (`*_cache`, `*_queue`, `*_cable`). `bin/rails db:prepare` creates them on boot. A Kamal configuration template is available in `config/deploy.yml`.
