# library-api

## Requisitos

- Ruby 4.0 (`/.ruby-version`)
- PostgreSQL 18
- Bundler

Com Docker: `docker compose up` sobe PostgreSQL, Redis, MinIO, app (porta 3000), Sidekiq e Swagger UI (porta 3001).

## Setup local

```bash
bin/setup
```

Variáveis relevantes: `DATABASE_*`, `REDIS_URL` (filas Active Job / Sidekiq; padrão local `redis://localhost:6379/0`), `DEVISE_SECRET_KEY` (produção), `MINIO_*` (Active Storage), `CORS_ORIGINS` (produção, lista separada por vírgula).

Jobs em background: com Docker, o serviço `sidekiq` processa a fila. Sem Docker, rode `bundle exec sidekiq -C config/sidekiq.yml` (Redis acessível em `REDIS_URL`) em outro terminal.

## Testes e CI

```bash
bundle exec rspec
bin/ci
```

O `bin/ci` executa setup, RSpec, `bundler-audit` e `brakeman`.

## API

- Versionamento: cabeçalho `X-Version: v1`
- Autenticação admin/reader: JWT via Devise (`Authorization: Bearer <token>`)
- Documentação OpenAPI: [`openapi/admin-api-docs.yml`](openapi/admin-api-docs.yml) e [`openapi/reader-api-docs.yml`](openapi/reader-api-docs.yml)
- Swagger UI (Docker): http://localhost:3001

### Exceção multipart

Upload de capa: `PUT /admin/books/:book_id/cover` com `Content-Type: multipart/form-data` e campo `cover` (PNG/JPEG, máx. 2 MB). Demais endpoints usam JSON:API.

## Deploy

Deploy via [Kamal](config/deploy.yml).
