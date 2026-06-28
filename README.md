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

# 3. Start Postgres
docker compose up -d db

# 4. Run migrations
migrate-up

# 5. Start the API
cd apps/api && go run ./cmd/server

# 6. Start the web (new terminal)
cd apps/web && npm run dev
```

API runs on `http://localhost:8080`
Web runs on `http://localhost:3000`

## Database

We use [golang-migrate](https://github.com/golang-migrate/migrate) to manage database migrations.

### Setup

1. Copy the environment file and fill in your values:
```bash
   cp .env.example .env
```

2. Start Postgres:
```bash
   docker compose up -d db
```

### Running migrations

```bash
# run all pending migrations
source .env && migrate -path db/migrations -database $DATABASE_URL up

# roll back the last migration
source .env && migrate -path db/migrations -database $DATABASE_URL down 1

# roll back all migrations
source .env && migrate -path db/migrations -database $DATABASE_URL down
```

### Creating a new migration

```bash
migrate create -ext sql -dir db/migrations -seq <name>
```

This generates two files:
- `db/migrations/XXXXXX_<name>.up.sql` — what to change
- `db/migrations/XXXXXX_<name>.down.sql` — how to undo it

Always write both files before running the migration.

### Aliases (optional but recommended)

Add these to your `~/.zshrc` to save typing:

```bash
echo 'alias migrate-up="source .env && migrate -path db/migrations -database \$DATABASE_URL up"' >> ~/.zshrc
echo 'alias migrate-down="source .env && migrate -path db/migrations -database \$DATABASE_URL down"' >> ~/.zshrc
echo 'alias migrate-create="migrate create -ext sql -dir db/migrations -seq"' >> ~/.zshrc
```

Then reload:

```bash
source ~/.zshrc
```

Now you can use:

```bash
migrate-up               # run all pending migrations
migrate-down             # roll back last migration
migrate-create <name>    # create a new migration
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