# Data and performance

How the exam dataset is imported and how the queries stay fast.

## Dataset

The full dataset (about 1 million rows) is not committed. Download the 2024 exam score CSV and place it at `db/data/diem_thi_thpt_2024.csv`, which is git-ignored.

The importer accepts the dataset's original Vietnamese headers (`sbd, toan, ngu_van, ngoai_ngu, vat_li, hoa_hoc, sinh_hoc, lich_su, dia_li, gdcd, ma_ngoai_ngu`) as well as the English column names used by the app. It:

- inserts rows in batches with `upsert_all`, so re-running an import is safe;
- skips rows with an invalid registration number or a score outside 0–10;
- clears the cached statistics when it finishes.

```bash
bin/rails "scores:import[path/to/file.csv]"   # or: CSV_PATH=... bin/rails db:seed
```

## Performance

Statistics are computed in a single SQL query using `COUNT(*) FILTER (...)` and cached for 12 hours. The Group A ranking uses an expression index on `math + physics + chemistry`. Measured on 1 million rows:

| Operation | Time |
| --- | --- |
| Statistics, uncached | about 0.5 s |
| Statistics, cached | about 0 s |
| Top 10 Group A | about 10 ms |
| Full CSV import | about 2 min |
