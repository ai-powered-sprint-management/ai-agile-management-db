# Orbit PostgreSQL Database

This folder owns the local PostgreSQL runtime and the SQL reference migration for Orbit, the AI-powered Agile sprint management application.

## Requirements

Choose one:

- Docker Desktop, recommended for local development
- PostgreSQL 12 or newer installed locally with `psql` available on PATH

## Option A: Start PostgreSQL with Docker

From this folder:

```bash
docker compose up -d
```

This creates:

```text
Database: agile_sprint
User:     agile_user
Password: agile_password
Host:     localhost
Port:     5432
```

Check the container:

```bash
docker compose ps
docker compose logs postgres
```

Stop it without deleting data:

```bash
docker compose stop
```

Stop it and delete the database volume:

```bash
docker compose down -v
```

## Option B: Create PostgreSQL Locally

Open `psql` as a PostgreSQL administrator and run:

```sql
CREATE USER agile_user WITH PASSWORD 'agile_password';
CREATE DATABASE agile_sprint OWNER agile_user;
GRANT ALL PRIVILEGES ON DATABASE agile_sprint TO agile_user;
```

Then connect to the database:

```bash
psql postgresql://agile_user:agile_password@localhost:5432/agile_sprint
```

## Migrations

The executable migration system is maintained by Alembic in:

```text
../ai-agile-mangement-be/alembic/
```

The SQL files in `migrations/` are reference/manual equivalents for the backend Alembic revisions. Use Alembic as the normal workflow so migration history remains tracked. The backend migration chain currently includes the initial Agile schema, database-backed users, Scrum/RAG tables, embedding-model metadata, and pgvector similarity storage.

The Docker PostgreSQL service uses `pgvector/pgvector:pg16`, which provides the `vector` extension. Revision `0007_pgvector_embeddings` changes RAG embeddings to 1536-dimensional pgvector values and creates a cosine HNSW index.

Revision 0007 copies existing JSON embeddings into pgvector and refuses to migrate rows whose embeddings are not 1536-dimensional arrays. Back up the database before applying migrations and test the upgrade on a production-like copy. Re-index documents after changing embedding providers or models; retrieval only compares chunks created by the active model. In production, configure a semantic embedding provider and `AI_API_KEY`; the deterministic local hashed-token fallback is disabled.

From the backend folder:

```bash
cd ../ai-agile-mangement-be
python -m venv .venv
.\.venv\Scripts\Activate.ps1
pip install -r requirements.txt
Copy-Item .env.example .env
alembic upgrade head
python -m app.seed
```

On macOS/Linux, activate the environment with:

```bash
source .venv/bin/activate
```

To inspect migration state:

```bash
alembic current
alembic history
```

To roll back the latest migration:

```bash
alembic downgrade -1
```

## Database Model

- `projects`: project/workspace metadata
- `sprints`: sprint dates and capacity
- `stories`: backlog and sprint stories, estimates, priorities, statuses, AI signals
- `teams`: project delivery groups
- `team_members`: member names, roles, initials, and availability
- `users`: development login accounts with PBKDF2 password hashes
- `knowledge_documents` and `knowledge_chunks`: indexed source documents, chunk text, and model-tagged embeddings for RAG

The seed creates the Northstar platform project, Sprint 24, four delivery teams, eight members, four example stories, and two development login personas.

## Development Login Personas

These accounts are for local testing only:

| Username | Password | Display name | Role |
|---|---|---|---|
| `tester` | `tester123` | Sprint Tester | Tester |
| `suraj` | `1234` | Suraj Maurya | Admin |

After login, the frontend header can switch the displayed working persona between all seeded team members. This is a UI testing convenience; it does not change authentication or authorization.

## Connection String

The backend expects:

```text
postgresql+psycopg://agile_user:agile_password@localhost:5432/agile_sprint
```

For an existing local PostgreSQL installation, set `DATABASE_URL` in the backend `.env` to that server's actual credentials. Never commit production passwords or reuse these development credentials outside local testing.
