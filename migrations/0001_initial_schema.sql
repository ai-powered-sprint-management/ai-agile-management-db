-- Reference SQL for the Alembic migration in ../ai-agile-mangement-be/alembic/versions/0001_initial_schema.py
-- Recommended application workflow: run `alembic upgrade head` from the backend folder.

CREATE EXTENSION IF NOT EXISTS "pgcrypto";

CREATE TYPE story_priority AS ENUM ('high', 'medium', 'low');
CREATE TYPE story_status AS ENUM ('todo', 'progress', 'review', 'done');
CREATE TYPE member_status AS ENUM ('available', 'sprint');

CREATE TABLE projects (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(), code VARCHAR(20) NOT NULL UNIQUE,
    name VARCHAR(120) NOT NULL, description TEXT NOT NULL, created_at TIMESTAMPTZ DEFAULT now()
);
CREATE TABLE sprints (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(), project_id UUID NOT NULL REFERENCES projects(id) ON DELETE CASCADE,
    name VARCHAR(80) NOT NULL, start_date DATE NOT NULL, end_date DATE NOT NULL, capacity_points INTEGER NOT NULL DEFAULT 0
);
CREATE TABLE teams (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(), project_id UUID NOT NULL REFERENCES projects(id) ON DELETE CASCADE,
    name VARCHAR(100) NOT NULL, short_name VARCHAR(50) NOT NULL
);
CREATE TABLE team_members (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(), team_id UUID NOT NULL REFERENCES teams(id) ON DELETE CASCADE,
    name VARCHAR(120) NOT NULL, role VARCHAR(120) NOT NULL, initials VARCHAR(5) NOT NULL,
    status member_status NOT NULL DEFAULT 'available'
);
CREATE TABLE stories (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(), project_id UUID NOT NULL REFERENCES projects(id) ON DELETE CASCADE,
    sprint_id UUID REFERENCES sprints(id) ON DELETE SET NULL, key VARCHAR(30) NOT NULL, title VARCHAR(240) NOT NULL,
    story_type VARCHAR(50) NOT NULL DEFAULT 'Feature', priority story_priority NOT NULL DEFAULT 'medium',
    points INTEGER NOT NULL DEFAULT 3, status story_status NOT NULL DEFAULT 'todo', owner_initials VARCHAR(5) NOT NULL,
    ai_signal VARCHAR(80) NOT NULL DEFAULT 'Needs review', UNIQUE(project_id, key)
);
