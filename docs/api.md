# API

The JSON API and the score levels it reports.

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
