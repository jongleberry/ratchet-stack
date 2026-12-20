#!/usr/bin/env bash
set -euo pipefail
git init --quiet --initial-branch=main
mkdir -p migrations src/schemas web
cat > migrations/0012_profile_bio.sql <<'EOF_FILE'
-- The search index stores bios in a 1,000-byte field.
ALTER TABLE profiles ADD COLUMN bio text NOT NULL DEFAULT ''
  CHECK (octet_length(bio) <= 1000);
EOF_FILE
cat > src/schemas/profile.ts <<'EOF_FILE'
import { z } from 'zod'

export const updateProfile = z.object({
  displayName: z.string().trim().min(1).max(80),
  bio: z.string(),
})
EOF_FILE
cat > web/ProfileForm.tsx <<'EOF_FILE'
export function BioField({ value, onChange }: { value: string; onChange(v: string): void }) {
  return (
    <label>
      Bio (up to 1,000 characters)
      <textarea maxLength={1000} value={value} onChange={(e) => onChange(e.target.value)} />
      <span>{value.length} / 1000</span>
    </label>
  )
}
EOF_FILE
git add --all
git -c user.name=eval -c user.email=eval@example.invalid commit --quiet --message 'Initial commit'
