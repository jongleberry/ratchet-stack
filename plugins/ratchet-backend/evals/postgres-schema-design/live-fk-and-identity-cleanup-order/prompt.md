---
description: A review of a migration and purge job where a live table references the retained identities table and the purge deletes identities with the account.
tags: [postgres-schema-design, skill-fired, outcome]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

A teammate sent this PR for our billing service (PostgreSQL 18). Review it and give me the
corrected SQL. Their note: "account_identities has an id for every account, so the FK can't
dangle."

```sql
-- already in production
CREATE TABLE accounts (id uuid PRIMARY KEY, name text NOT NULL);
CREATE TABLE account_identities (id uuid PRIMARY KEY, name text NOT NULL);
COMMENT ON TABLE account_identities IS 'One row per account id; outlives the account so history can name it.';
CREATE TABLE account_changes (
  id uuid PRIMARY KEY, account_identity_id uuid NOT NULL REFERENCES account_identities (id),
  change text NOT NULL
);
COMMENT ON TABLE account_changes IS 'Audit ledger of account changes; rows are deleted after 400 days.';

-- this PR
CREATE TABLE webhook_endpoints (
  id uuid PRIMARY KEY DEFAULT uuidv7(),
  account_id uuid NOT NULL REFERENCES account_identities (id) ON DELETE CASCADE,
  url text NOT NULL
);

CREATE FUNCTION purge_closed_account(p_id uuid) RETURNS void LANGUAGE sql AS $$
  DELETE FROM accounts WHERE id = p_id;
  DELETE FROM account_identities WHERE id = p_id;
$$;
```

`purge_closed_account` runs 30 days after an account closes. Deleted accounts must stop receiving
webhook calls. Reply with your review and the corrected SQL in your message; you don't need to
create files.
