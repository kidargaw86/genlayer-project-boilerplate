# Genbo Monorepo

Genbo is a multi-app repository with backend, web admin, mobile app, and documentation in one place.

## Project Structure

- `api/` Laravel API (Clean Architecture direction, Swagger/OpenAPI-ready).
- `client/` Angular admin web application.
- `mobile/` Flutter mobile application for end users.
- `doc/` General documentation (architecture, user guides, and operational docs).

## Local Run Commands

### API

```bash
cd api
php artisan serve
```

Default: `http://localhost:8800`

### Client

```bash
cd client
npm install
npm start
```

Default: `http://localhost:7700`

### Mobile

```bash
cd mobile
flutter pub get
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8800
```

## API Health Check

- Endpoint: `GET /api/health`
- Expected response:

```json
{
  "status": "ok",
  "service": "laravel-api",
  "timestamp": "2026-01-01T00:00:00+00:00"
}
```

## Git Workflow (PR-First)

- Never push directly to `main`.
- Create feature branches from `main`.
- Open a Pull Request and wait for CI checks.
- Merge through PR only.

See `.github/BRANCHING_RULES.md` for standard naming conventions and branch policy details.
