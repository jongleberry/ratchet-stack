# Ops notes

- `events` is written by the ingest service. It is paused for December events until the
  partition exists (they queue upstream), so nothing writes December rows while the migration runs.
- The December range is not created yet. A backfill on 2026-12-01 wrote about 40 million events
  for December into `events_default`, because no December partition existed. They are still there.
- December bounds: `FROM ('0194d5b0-e400-7000-8000-000000000000') TO ('0196d4be-4c00-7000-8000-000000000000')`.
