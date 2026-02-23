ALTER TABLE food_entries ADD COLUMN updated_at TEXT NOT NULL DEFAULT (datetime('now'));
ALTER TABLE food_entries ADD COLUMN deleted_at TEXT;

ALTER TABLE sessions ADD COLUMN updated_at TEXT NOT NULL DEFAULT (datetime('now'));
ALTER TABLE sessions ADD COLUMN deleted_at TEXT;

CREATE TABLE IF NOT EXISTS entitlements (
    id TEXT PRIMARY KEY,
    code TEXT NOT NULL UNIQUE,
    title TEXT,
    description TEXT
);

CREATE TABLE IF NOT EXISTS user_entitlements (
    user_id TEXT NOT NULL,
    entitlement_id TEXT NOT NULL,
    expires_at TEXT,
    created_at TEXT NOT NULL DEFAULT (datetime('now')),
    PRIMARY KEY (user_id, entitlement_id),
    FOREIGN KEY (user_id) REFERENCES users(id),
    FOREIGN KEY (entitlement_id) REFERENCES entitlements(id)
);

CREATE INDEX IF NOT EXISTS idx_user_entitlements_user_id ON user_entitlements(user_id);

INSERT OR IGNORE INTO entitlements (id, code, title, description)
VALUES
  ('llm_chat', 'llm_chat', 'LLM Chat', 'Access to LLM chat streaming'),
  ('multi_device_sync', 'multi_device_sync', 'Multi-device Sync', 'Sync across devices');
