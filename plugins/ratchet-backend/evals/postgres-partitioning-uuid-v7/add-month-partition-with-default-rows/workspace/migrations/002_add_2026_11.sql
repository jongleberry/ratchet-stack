-- November's range, added after October. Same pattern each month.
CREATE TABLE events_2026_11 PARTITION OF events
  FOR VALUES FROM ('019263e1-8c00-7000-8000-000000000000') TO ('0194d5b0-e400-7000-8000-000000000000');
