-- Normalize legacy SQLite timestamps (YYYY-MM-DD HH:MM:SS) to RFC3339 with millis and Z.

-- Helper rule: if there is a space separator and no 'T', convert and append '.000Z'.
UPDATE users
SET created_at = replace(created_at, ' ', 'T') || '.000Z'
WHERE created_at LIKE '% %' AND created_at NOT LIKE '%T%';

UPDATE sessions
SET created_at = replace(created_at, ' ', 'T') || '.000Z'
WHERE created_at LIKE '% %' AND created_at NOT LIKE '%T%';

UPDATE sessions
SET updated_at = replace(updated_at, ' ', 'T') || '.000Z'
WHERE updated_at LIKE '% %' AND updated_at NOT LIKE '%T%';

UPDATE sessions
SET deleted_at = replace(deleted_at, ' ', 'T') || '.000Z'
WHERE deleted_at LIKE '% %' AND deleted_at NOT LIKE '%T%';

UPDATE messages
SET created_at = replace(created_at, ' ', 'T') || '.000Z'
WHERE created_at LIKE '% %' AND created_at NOT LIKE '%T%';

UPDATE food_entries
SET eaten_at = replace(eaten_at, ' ', 'T') || '.000Z'
WHERE eaten_at LIKE '% %' AND eaten_at NOT LIKE '%T%';

UPDATE food_entries
SET created_at = replace(created_at, ' ', 'T') || '.000Z'
WHERE created_at LIKE '% %' AND created_at NOT LIKE '%T%';

UPDATE food_entries
SET updated_at = replace(updated_at, ' ', 'T') || '.000Z'
WHERE updated_at LIKE '% %' AND updated_at NOT LIKE '%T%';

UPDATE food_entries
SET deleted_at = replace(deleted_at, ' ', 'T') || '.000Z'
WHERE deleted_at LIKE '% %' AND deleted_at NOT LIKE '%T%';

UPDATE user_entitlements
SET created_at = replace(created_at, ' ', 'T') || '.000Z'
WHERE created_at LIKE '% %' AND created_at NOT LIKE '%T%';

UPDATE user_entitlements
SET expires_at = replace(expires_at, ' ', 'T') || '.000Z'
WHERE expires_at LIKE '% %' AND expires_at NOT LIKE '%T%';

-- If any timestamps are already RFC3339 but end with +00:00, rewrite to Z.
UPDATE sessions SET created_at = replace(created_at, '+00:00', 'Z') WHERE created_at LIKE '%+00:00';
UPDATE sessions SET updated_at = replace(updated_at, '+00:00', 'Z') WHERE updated_at LIKE '%+00:00';
UPDATE sessions SET deleted_at = replace(deleted_at, '+00:00', 'Z') WHERE deleted_at LIKE '%+00:00';
UPDATE food_entries SET eaten_at = replace(eaten_at, '+00:00', 'Z') WHERE eaten_at LIKE '%+00:00';
UPDATE food_entries SET created_at = replace(created_at, '+00:00', 'Z') WHERE created_at LIKE '%+00:00';
UPDATE food_entries SET updated_at = replace(updated_at, '+00:00', 'Z') WHERE updated_at LIKE '%+00:00';
UPDATE food_entries SET deleted_at = replace(deleted_at, '+00:00', 'Z') WHERE deleted_at LIKE '%+00:00';
UPDATE user_entitlements SET created_at = replace(created_at, '+00:00', 'Z') WHERE created_at LIKE '%+00:00';
UPDATE user_entitlements SET expires_at = replace(expires_at, '+00:00', 'Z') WHERE expires_at LIKE '%+00:00';
UPDATE users SET created_at = replace(created_at, '+00:00', 'Z') WHERE created_at LIKE '%+00:00';
UPDATE messages SET created_at = replace(created_at, '+00:00', 'Z') WHERE created_at LIKE '%+00:00';

-- Ensure all Z timestamps include millis (append .000 when missing).
UPDATE sessions
SET created_at = replace(created_at, 'Z', '.000Z')
WHERE created_at LIKE '%Z' AND created_at NOT LIKE '%.%Z';
UPDATE sessions
SET updated_at = replace(updated_at, 'Z', '.000Z')
WHERE updated_at LIKE '%Z' AND updated_at NOT LIKE '%.%Z';
UPDATE sessions
SET deleted_at = replace(deleted_at, 'Z', '.000Z')
WHERE deleted_at LIKE '%Z' AND deleted_at NOT LIKE '%.%Z';
UPDATE food_entries
SET eaten_at = replace(eaten_at, 'Z', '.000Z')
WHERE eaten_at LIKE '%Z' AND eaten_at NOT LIKE '%.%Z';
UPDATE food_entries
SET created_at = replace(created_at, 'Z', '.000Z')
WHERE created_at LIKE '%Z' AND created_at NOT LIKE '%.%Z';
UPDATE food_entries
SET updated_at = replace(updated_at, 'Z', '.000Z')
WHERE updated_at LIKE '%Z' AND updated_at NOT LIKE '%.%Z';
UPDATE food_entries
SET deleted_at = replace(deleted_at, 'Z', '.000Z')
WHERE deleted_at LIKE '%Z' AND deleted_at NOT LIKE '%.%Z';
UPDATE users
SET created_at = replace(created_at, 'Z', '.000Z')
WHERE created_at LIKE '%Z' AND created_at NOT LIKE '%.%Z';
UPDATE messages
SET created_at = replace(created_at, 'Z', '.000Z')
WHERE created_at LIKE '%Z' AND created_at NOT LIKE '%.%Z';
UPDATE user_entitlements
SET created_at = replace(created_at, 'Z', '.000Z')
WHERE created_at LIKE '%Z' AND created_at NOT LIKE '%.%Z';
UPDATE user_entitlements
SET expires_at = replace(expires_at, 'Z', '.000Z')
WHERE expires_at LIKE '%Z' AND expires_at NOT LIKE '%.%Z';

