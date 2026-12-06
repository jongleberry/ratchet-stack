-- November's range, added after October. Same pattern each month.
CREATE TABLE events_2026_11 PARTITION OF events
  FOR VALUES FROM ('01a19467-e800-7000-8000-000000000000') TO ('01a22ee6-b000-7000-8000-000000000000');
