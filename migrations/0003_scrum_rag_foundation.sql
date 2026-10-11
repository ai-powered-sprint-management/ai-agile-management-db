-- Reference SQL for backend Alembic revision 0003_scrum_rag_foundation.
ALTER TABLE sprints ADD COLUMN goal VARCHAR(240) NOT NULL DEFAULT 'Deliver the highest-value usable increment';
ALTER TABLE sprints ADD COLUMN review_notes TEXT;
ALTER TABLE sprints ADD COLUMN retrospective_notes TEXT;
ALTER TABLE stories ADD COLUMN acceptance_criteria TEXT NOT NULL DEFAULT '';
ALTER TABLE stories ADD COLUMN done BOOLEAN NOT NULL DEFAULT false;

CREATE TABLE impediments (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    sprint_id UUID NOT NULL REFERENCES sprints(id) ON DELETE CASCADE,
    title VARCHAR(240) NOT NULL,
    description TEXT NOT NULL DEFAULT '',
    resolved BOOLEAN NOT NULL DEFAULT false
);

CREATE TABLE knowledge_documents (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    project_id UUID NOT NULL REFERENCES projects(id) ON DELETE CASCADE,
    source_type VARCHAR(50) NOT NULL,
    title VARCHAR(240) NOT NULL,
    source_uri VARCHAR(500),
    content_hash VARCHAR(64) NOT NULL,
    created_at TIMESTAMPTZ DEFAULT now(),
    UNIQUE(project_id, content_hash)
);

CREATE TABLE knowledge_chunks (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    document_id UUID NOT NULL REFERENCES knowledge_documents(id) ON DELETE CASCADE,
    chunk_index INTEGER NOT NULL,
    content TEXT NOT NULL,
    embedding JSONB,
    UNIQUE(document_id, chunk_index)
);