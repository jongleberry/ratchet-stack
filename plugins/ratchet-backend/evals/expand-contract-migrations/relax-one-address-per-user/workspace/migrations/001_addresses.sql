CREATE TABLE addresses (
  id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  user_id bigint NOT NULL REFERENCES users (id),
  line1 text NOT NULL,
  city text NOT NULL,
  postcode text NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now(),
  CONSTRAINT addresses_user_id_key UNIQUE (user_id)
);
