-- Reference SQL for backend Alembic revision 0004_embedding_model.
ALTER TABLE knowledge_chunks
    ADD COLUMN embedding_model VARCHAR(100) NOT NULL DEFAULT 'local-hash-128';
