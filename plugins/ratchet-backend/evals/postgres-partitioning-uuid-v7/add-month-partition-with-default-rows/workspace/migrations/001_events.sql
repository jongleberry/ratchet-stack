-- min_uuidv7(ts): the smallest UUIDv7 whose timestamp is ts. Partition bounds come from it.
CREATE FUNCTION min_uuidv7(ts timestamptz) RETURNS uuid LANGUAGE sql IMMUTABLE AS $$
  SELECT encode(
    overlay('\x00000000000070008000000000000000'::bytea
            PLACING substring(int8send((extract(epoch FROM ts) * 1000)::bigint) FROM 3) FROM 1 FOR 6),
    'hex')::uuid
$$;

CREATE TABLE events (
  id uuid NOT NULL,
  account_id uuid NOT NULL,
  kind text NOT NULL,
  body jsonb NOT NULL,
  CONSTRAINT events_pkey PRIMARY KEY (id)
) PARTITION BY RANGE (id);

CREATE TABLE events_default PARTITION OF events DEFAULT;

CREATE TABLE events_2026_10 PARTITION OF events
  FOR VALUES FROM ('018ff2c4-2c00-7000-8000-000000000000') TO ('019263e1-8c00-7000-8000-000000000000');
