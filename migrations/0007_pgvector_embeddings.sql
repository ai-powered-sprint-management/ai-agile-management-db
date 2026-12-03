-- Reference SQL for backend Alembic revision 0007_pgvector_embeddings.
BEGIN;

CREATE EXTENSION IF NOT EXISTS vector;

ALTER TABLE knowledge_chunks
    ADD COLUMN embedding_vector vector(1536);

DO $$
BEGIN
    IF EXISTS (
        SELECT 1
        FROM knowledge_chunks
        WHERE embedding IS NOT NULL
          AND CASE
              WHEN jsonb_typeof(embedding::jsonb) = 'array'
              THEN jsonb_array_length(embedding::jsonb) <> 1536
              ELSE TRUE
          END
    ) THEN
        RAISE EXCEPTION
            'Cannot migrate knowledge_chunks: embeddings must be arrays of exactly 1536 values';
    END IF;
END
$$;

UPDATE knowledge_chunks
SET embedding_vector = embedding::text::vector
WHERE embedding IS NOT NULL;

CREATE INDEX IF NOT EXISTS ix_knowledge_chunks_embedding_cosine
    ON knowledge_chunks
    USING hnsw (embedding_vector vector_cosine_ops);

ALTER TABLE knowledge_chunks DROP COLUMN embedding;
ALTER TABLE knowledge_chunks RENAME COLUMN embedding_vector TO embedding;

COMMIT;
