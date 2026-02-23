-- Add phone-based auth fields to users.

ALTER TABLE users ADD COLUMN phone TEXT;

-- SQLite UNIQUE allows multiple NULLs, so this keeps phone optional while enforcing uniqueness.
CREATE UNIQUE INDEX IF NOT EXISTS idx_users_phone ON users(phone);

