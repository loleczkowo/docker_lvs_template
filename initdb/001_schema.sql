CREATE TABLE IF NOT EXISTS users (
  id BIGSERIAL PRIMARY KEY,
  nickname TEXT NOT NULL UNIQUE,
  description TEXT,
  balance BIGINT DEFAULT 0,
  blocked_since TIMESTAMPTZ,
  is_mod BOOLEAN NOT NULL DEFAULT FALSE,
  display_name TEXT,
  email TEXT UNIQUE,
  password_hash TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS servers (
  id BIGSERIAL PRIMARY KEY,
  name TEXT NOT NULL,
  ip_address INET NOT NULL,
  port INTEGER NOT NULL CHECK (port > 0 AND port < 65536)
);

CREATE TABLE IF NOT EXISTS videos (
  id BIGSERIAL PRIMARY KEY,
  title TEXT NOT NULL,
  description TEXT,
  server_id BIGINT NOT NULL REFERENCES servers(id) ON DELETE RESTRICT,
  file_path TEXT NOT NULL,
  owner_id BIGINT NOT NULL REFERENCES users(id) ON DELETE RESTRICT,
  views BIGINT NOT NULL DEFAULT 0,
  uploaded_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  blocked_since TIMESTAMPTZ,
  UNIQUE (server_id, file_path)
);

CREATE TABLE IF NOT EXISTS comments (
  id BIGSERIAL PRIMARY KEY,
  video_id BIGINT NOT NULL REFERENCES videos(id) ON DELETE CASCADE,
  user_id  BIGINT NOT NULL REFERENCES users(id) ON DELETE RESTRICT,
  content  TEXT NOT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS connections (
  id BIGSERIAL PRIMARY KEY,
  user_id BIGINT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  token_hash TEXT NOT NULL UNIQUE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  last_used TIMESTAMPTZ
);

CREATE TABLE IF NOT EXISTS reports (
  id BIGSERIAL PRIMARY KEY,
  report_type TEXT NOT NULL CHECK (report_type IN ('video','comment','user')),
  target_id BIGINT NOT NULL,
  reported_by BIGINT NOT NULL REFERENCES users(id) ON DELETE RESTRICT,
  time_of_report TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  reason TEXT
);

-- bcrypt hash for "test123"
INSERT INTO users (nickname, description, balance, is_mod, display_name, email, password_hash)
VALUES ('testaccount1', 'Default test account', 0, false, 'Test Account 1', 'test1@example.com',
        '$2y$12$9H8IGax.sCLnKfejS4KvFe9zJ0jCmbxYJjV05ZTcL7k1YIxg4W6Wy');
