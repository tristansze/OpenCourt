-- Database Design
CREATE TABLE users (
    id SERIAL PRIMARY KEY,
    name VARCHAR(120) NOT NULL,
    email VARCHAR(255) NOT NULL UNIQUE
);

CREATE TABLE facilities (
    id SERIAL PRIMARY KEY,
    name VARCHAR(200) NOT NULL UNIQUE,
    address VARCHAR(300) NOT NULL
);

CREATE TABLE courts (
    id SERIAL PRIMARY KEY,
    facility_id INTEGER NOT NULL REFERENCES facilities (id) ON DELETE RESTRICT,
    court_number VARCHAR(40) NOT NULL,
    CONSTRAINT uq_courts_facility_number UNIQUE (facility_id, court_number)
);

CREATE TABLE court_sessions (
    id SERIAL PRIMARY KEY,
    user_id INTEGER NOT NULL REFERENCES users (id) ON DELETE RESTRICT,
    court_id INTEGER NOT NULL REFERENCES courts (id) ON DELETE RESTRICT,
    started_at TIMESTAMPTZ NOT NULL,
    ended_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    CONSTRAINT ck_sessions_time_order CHECK (ended_at IS NULL OR ended_at > started_at)
);

CREATE TABLE session_players (
    id SERIAL PRIMARY KEY,
    session_id INTEGER NOT NULL REFERENCES court_sessions (id) ON DELETE CASCADE,
    user_id INTEGER NOT NULL REFERENCES users (id) ON DELETE RESTRICT,
    CONSTRAINT uq_session_player UNIQUE (session_id, user_id)
);

-- One open check-in per court
CREATE UNIQUE INDEX one_open_session_per_court
    ON court_sessions (court_id)
    WHERE ended_at IS NULL;

-- Usage report filtered by date range
CREATE INDEX sessions_by_start_time ON court_sessions (started_at);

-- Usage report filtered to one court and a date range
CREATE INDEX sessions_by_court_and_start_time ON court_sessions (court_id, started_at);
