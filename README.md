# Library API

REST API for library operations: catalog management (admin) and reader self-service. Built with **Rails 8.1** (API-only), **JSON:API** responses, and **PostgreSQL 18**.

Two versioned namespaces share the same host and require the `X-Version: v1` header:

| Namespace | Base path | Audience |
|-----------|-----------|----------|
| **Admin** | `/admin/*` | Staff: catalog, readers, loans, returns |
| **Reader** | `/reader/*` | Patrons: sign-up, browse books, loan history, preferences |

**Authentication:** [Devise](https://github.com/heartcombo/devise) with JWT (`Authorization: Bearer <token>`). Tokens can be revoked via `JwtDenyList`.

**Admin authorization:** [Pundit](https://github.com/varvet/pundit) with roles `library_manager` and `operator` (see [Admin roles](#admin-roles)).

## Features

### By area

| Area | Admin | Reader |
|------|-------|--------|
| Auth | `POST` / `DELETE` `/admin/sign_in`, `/admin/sign_out` | `/reader/sign_up`, `/reader/sign_in`, `/reader/sign_out` |
| Catalog | CRUD categories, authors, books; cover upload (multipart); book copies and discard | `GET /reader/books` |
| People | `POST /admin/readers`, `PATCH /admin/readers/:id/deactivate` | Self-registration via `/reader/sign_up` |
| Loans | `POST /admin/loans`, `GET /admin/loans`, `PATCH /admin/loans/:id/return` | `GET /reader/loans` (history) |
| Other | — | `PATCH /reader/preferences` (app preferences, `hstore`) |

### Business rules

- Each reader may have at most **3 active loans** at a time.
- Book cover: **PNG or JPEG**, maximum **2 MB**.
- Book copies support **soft delete** (discarded copies are not physically removed from storage semantics exposed to clients).

### Admin roles

| Role | Typical permissions |
|------|---------------------|
| `library_manager` | Full catalog: categories, authors, books, covers, creating book copies |
| `operator` | Loans, returns, reader registration and deactivation; some book operations per policy |

Deactivating a reader schedules a background job that removes the linked `reader_user` and clears CPF after deactivation.

## Stack

| Layer | Technology |
|-------|------------|
| Runtime | Ruby 4.0.4, Rails 8.1.3 |
| Database | PostgreSQL 18 |
| Cache | solid_cache |
| Background jobs | Sidekiq 8, Redis 7 |
| File storage | Active Storage (MinIO/S3 in Docker; local disk otherwise) |
| API | JSON:API ([jsonapi-serializer](https://github.com/jsonapi-serializer/jsonapi-serializer)), Pagy, Versionist, rack-cors |
| Authorization | Pundit |
| Deploy | [Kamal](https://kamal-deploy.org), Thruster, Docker |


## Requirements

- Ruby 4.0.4 (see [`.ruby-version`](.ruby-version))
- PostgreSQL 18
- Bundler

With Docker, `docker compose up` starts PostgreSQL, Redis, MinIO, the Rails app (port **3000**), Sidekiq, and Swagger UI (port **3001**).

## Setup and running

### Docker (recommended)

```bash
docker compose up
```

| Service | URL / port |
|---------|------------|
| API | http://localhost:3000 |
| Swagger UI | http://localhost:3001 |
| MinIO console | http://localhost:9001 (`minioadmin` / `minioadmin` by default) |
| PostgreSQL | `localhost:5432` |
| Redis | `localhost:6379` |

After the first boot, load development seed data:

```bash
docker compose exec app bin/rails db:seed
```

Sidekiq runs in the `sidekiq` service; no extra terminal needed.

### Local (without the app container)

1. Run **PostgreSQL** and **Redis** locally (defaults in [`config/database.yml`](config/database.yml): user `postgres`, password `postgres`, host `localhost:5432`).
2. Install gems and prepare the database:

   ```bash
   bin/setup
   ```

   Options: `--reset` (recreate DB), `--skip-server` (do not start the server after setup).

3. Start the API:

   ```bash
   bin/rails server
   ```

4. Start the job worker (separate terminal):

   ```bash
   bundle exec sidekiq -C config/sidekiq.yml
   ```

   Requires Redis at `REDIS_URL` (default `redis://localhost:6379/0`).

**Active Storage:** Without `ACTIVE_STORAGE_SERVICE=minio`, development uses the **disk** service ([`config/storage.yml`](config/storage.yml)). Book **cover upload** needs MinIO (Docker) or a configured S3-compatible endpoint.

### Development seed data

When `RAILS_ENV=development`, [`db/seeds.rb`](db/seeds.rb) creates:

| Resource | Values |
|----------|--------|
| Admin user | `admin.user@email.com` / `123456`, roles `library_manager`, `operator` |
| Sample book | *Dom Casmurro* with category, author, and metadata |

### Environment variables

| Variable | Purpose | Local default (typical) |
|----------|---------|------------------------|
| `DATABASE_HOST` | PostgreSQL host | `localhost` |
| `LIBRARY_API_DATABASE_PASSWORD` | Production DB password | — |
| `REDIS_URL` | Sidekiq / job backend | `redis://localhost:6379/0` |
| `DEVISE_SECRET_KEY` | JWT signing in production | required in prod |
| `MINIO_ENDPOINT`, `MINIO_ACCESS_KEY_ID`, `MINIO_SECRET_ACCESS_KEY`, `MINIO_BUCKET` | S3-compatible storage | set by Docker Compose |
| `ACTIVE_STORAGE_SERVICE` | Storage backend name | `minio` in Docker; `local` otherwise |
| `CORS_ORIGINS` | Allowed origins (production) | comma-separated list |
| `APP_DEFAULT_HOST`, `APP_DEFAULT_PORT`, `APP_DEFAULT_PROTOCOL` | Base URL for pagination links | `localhost`, `3000`, `http` |

### Health check

```http
GET /up
```

Returns Rails health status (no versioning header required).

## Tests and quality

### RSpec

```bash
bundle exec rspec
```

Run a single file:

```bash
bundle exec rspec spec/requests/v1/admin/books_controller_spec.rb
```

| Tool | Role |
|------|------|
| RSpec Rails 8 | Examples |
| FactoryBot | Test data |
| Shoulda-matchers | Model/controller matchers |
| Timecop | Time helpers |

**Coverage:** [SimpleCov](spec/support/coverage.rb) writes a report to `coverage/` after the suite runs.

Test database: `library_api_test` (same host/credentials as development in [`config/database.yml`](config/database.yml)).

### Local CI

```bash
bin/ci
```

Runs ([`config/ci.rb`](config/ci.rb)):

1. `bin/setup --skip-server`
2. `bundle exec rspec`
3. `bin/bundler-audit`
4. `bin/brakeman` (quiet, exit on warnings/errors)

### Development tools

| Tool | Command | Purpose |
|------|---------|---------|
| RuboCop | `bundle exec rubocop` | Style and Rails/RSpec cops |
| Reek | `bundle exec reek` | Code smells ([`.reek.yml`](.reek.yml)) |
| Brakeman | `bin/brakeman` | Static security analysis |
| bundler-audit | `bin/bundler-audit` | Known vulnerabilities in gems |
| Bullet | enabled in development/test | N+1 query warnings |
| debug / pry-rails | console / breakpoints | Interactive debugging |

## API

### Versioning

Send on every request:

```http
X-Version: v1
```

### Authentication flow

1. Sign in (admin or reader) with JSON credentials; response includes `data.token` (JWT).
2. Call protected endpoints with:

   ```http
   Authorization: Bearer <token>
   ```

3. Sign out to revoke the current token (`DELETE` on the namespace `sign_out` route).

### JSON:API and pagination

- Request and response bodies follow **JSON:API** (`data`, `type`, `attributes`, `errors` for failures).
- Admin **collection** endpoints use nested query params:
  - `page[offset]` — page number, **starting at 1**
  - `page[limit]` — page size (default **20**, maximum **50**)
- Responses include root-level **`metadata`** (`total_count`, `total_pages`, `current_page_items`) and **`links`** (`first`, `last`, `next`, `prev`; `null` when not applicable).
- **Filters** and **`sort`** apply only where documented in OpenAPI for that endpoint.

### Multipart exception

All endpoints use JSON except book cover upload:

```http
PUT /admin/books/:book_id/cover
Content-Type: multipart/form-data
```

Form field: `cover` (PNG or JPEG, max 2 MB).

### OpenAPI and Swagger UI

Contract files (descriptions in **Portuguese**):

- [`openapi/admin-api-docs.yml`](openapi/admin-api-docs.yml) — admin API
- [`openapi/reader-api-docs.yml`](openapi/reader-api-docs.yml) — reader API

With Docker Compose, open **http://localhost:3001**, choose a spec, then:

1. **Authorize** with the JWT (paste the token **without** the `Bearer ` prefix; the UI adds it).
2. Add header `X-Version: v1` on requests (or use the spec’s global parameters where defined).

For full request/response schemas and examples, use the YAML files above.

### Quick start (curl)

Sign in as the seed admin and list books:

```bash
# Sign in
curl -s -X POST http://localhost:3000/admin/sign_in \
  -H 'Content-Type: application/json' \
  -H 'X-Version: v1' \
  -d '{"admin_user":{"email":"admin.user@email.com","password":"123456"}}'

# Use the token from data.token in the response:
TOKEN='<paste token here>'

curl -s http://localhost:3000/admin/books \
  -H 'Content-Type: application/json' \
  -H 'X-Version: v1' \
  -H "Authorization: Bearer ${TOKEN}"
```

## Repository layout

| Path | Description |
|------|-------------|
| `app/controllers/v1/admin/`, `app/controllers/v1/reader/` | HTTP endpoints |
| `app/services/` | Service objects (`ApplicationService`) |
| `app/policies/admin/` | Admin authorization rules |
| `openapi/` | OpenAPI 3 contract (Portuguese) |
| `spec/requests/` | Request specs (contract-oriented examples) |

## Deploy

Production deployment uses **[Kamal](https://kamal-deploy.org)** — see [`config/deploy.yml`](config/deploy.yml). Update server hosts and container registry before deploying; the checked-in file contains placeholders.
