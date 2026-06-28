## Getting started

### Prerequisites
- [Go](https://go.dev/dl/) 1.22+
- [Node.js](https://nodejs.org/) 18+
- [Docker](https://www.docker.com/products/docker-desktop/)
- [golang-migrate](https://github.com/golang-migrate/migrate) — `brew install golang-migrate`

### Setup

```bash
# 1. Clone the repo
git clone https://github.com/EdsonV1/tourney-hub.git
cd tourney-hub

# 2. Set up environment
cp .env.example .env
# open .env and set your own values if needed

# 3. Start Postgres
docker compose up -d db

# 4. Run migrations
migrate-up

# 5. Start the API (new terminal)
api

# 6. Start the web (new terminal)
cd apps/web && npm run dev
```

API runs on `http://localhost:8080`
Web runs on `http://localhost:3000`

---

## Database

We use [golang-migrate](https://github.com/golang-migrate/migrate) to manage database migrations.

### Running migrations

```bash
migrate-up               # run all pending migrations
migrate-down             # roll back last migration
migrate-create <name>    # create a new migration
```

### Creating a new migration

```bash
migrate-create <name>
```

This generates two files:
- `db/migrations/XXXXXX_<name>.up.sql` — what to change
- `db/migrations/XXXXXX_<name>.down.sql` — how to undo it

Always write both files before running the migration.

### Aliases

Add these to your `~/.zshrc`:

```bash
alias api="export \$(cat /Users/sandia/Documents/projects/tourney-hub/.env | grep -v '#' | grep -v '^\$' | xargs) && go run /Users/sandia/Documents/projects/tourney-hub/apps/api/cmd/server"

alias migrate-up="export \$(cat /Users/sandia/Documents/projects/tourney-hub/.env | grep -v '#' | grep -v '^\$' | xargs) && migrate -path /Users/sandia/Documents/projects/tourney-hub/db/migrations -database \$DATABASE_URL up"

alias migrate-down="export \$(cat /Users/sandia/Documents/projects/tourney-hub/.env | grep -v '#' | grep -v '^\$' | xargs) && migrate -path /Users/sandia/Documents/projects/tourney-hub/db/migrations -database \$DATABASE_URL down"

alias migrate-create="migrate create -ext sql -dir /Users/sandia/Documents/projects/tourney-hub/db/migrations -seq"
```

Then reload:

```bash
source ~/.zshrc
```

### Checking the database

Connect to Postgres running in Docker:

```bash
docker exec -it tourney-hub-db-1 psql -U th_user -d tournament_hub
```

Useful commands inside psql:

```sql
-- list all tables
\dt

-- inspect a specific table
\d table_name

-- exit
\q
```