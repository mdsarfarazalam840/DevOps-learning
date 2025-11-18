<!-- .github/copilot-instructions.md - Guidance for AI coding agents working in this repository -->

# Repo snapshot
- This is a small Node.js + PostgreSQL demo meant for Docker/Docker Compose workflows.
- Key files: `server.js`, `dockerfile`, `docker-compose.yml`, `package.json`, `Readme.md`, `troubleshoot.md`.

# Big picture / architecture
- Single service Express API (`server.js`) that talks to a PostgreSQL service named `db` in `docker-compose.yml`.
- DB access uses the `pg` Pool and environment variables: `PGHOST`, `PGUSER`, `PGPASSWORD`, `PGDATABASE`, `PGPORT`.
- Containers are orchestrated with `docker compose` and rely on Docker healthchecks + `depends_on: condition: service_healthy` to ensure DB readiness.
- The Dockerfile uses a multi-stage build: `builder` installs deps (via `npm ci`) and `runtime` stage runs the app as a non-root user. The runtime image only copies `package.json`, `node_modules`, and `server.js`.

# Developer workflows (commands that matter)
- Local development (hot reload): `npm run dev` (uses `nodemon`).
- Build and run with Compose: `docker compose up --build -d`.
- View runtime logs: `docker compose logs -f app` (and `docker compose logs -f db`).
- Test endpoints from host (examples in `Readme.md`):
  - `curl http://localhost:3000/health`
  - `curl -X POST -H "Content-Type: application/json" -d '{"name":"Alice","email":"a@ex.com"}' http://localhost:3000/users`
  - `curl http://localhost:3000/users`
- Stop and cleanup: `docker compose down`.
- Build a standalone image: `docker build -t <user>/node-docker-app:1.0.0 .` (ensure `package-lock.json` is present; see `troubleshoot.md`).

# Project-specific conventions & important patterns
- Healthchecks are used on both services: the app exposes `/health` and the Dockerfile adds an image-level `HEALTHCHECK` that probes that endpoint.
- Database initialization: `server.js` runs `initDb()` on startup to create the `users` table if it doesn't exist. Expect `DB init failed` logs if the DB is unreachable.
- Environment-first configuration: prefer using the Compose-defined env vars (`PGHOST=db`, `PGUSER=postgres`, etc.) rather than hard-coded values.
- Multi-stage Dockerfile: builder stage installs dev deps (`npm ci --production=false`) and runtime stage runs with `NODE_ENV=production` and a non-root user. When modifying dependencies or package files, update both `package.json` and `package-lock.json` and expect Docker cache behavior.

# Integration points & external dependencies
- PostgreSQL (image `postgres:15-alpine`) - persistent data stored in the `db-data` Docker volume.
- No external cloud services are used in the current codebase; network communication is internal to the Docker Compose network.

# Debugging tips (concrete, reproducible)
- If the app logs `DB init failed`:
  - Check `docker compose logs -f db` to ensure Postgres is healthy and `pg_isready` passes.
  - Confirm `PGHOST` resolves to `db` inside the app container (only works on the same Docker network).
- If `npm` install fails during Docker build: ensure `package-lock.json` is present (see `troubleshoot.md`); run `npm install` locally and commit the lockfile.
- To reproduce locally without Compose: create a custom Docker network, start the Postgres container on it, then run the app container on the same network with `PGHOST=db` (commands in `troubleshoot.md`).

# When making code changes (actionable rules for AI edits)
- If touching DB schema or queries, update `initDb()` in `server.js` and also consider migrations (not present here) — keep changes minimal and safe.
- Preserve the multi-stage Dockerfile intent: keep `npm ci` in the `builder` stage and only copy `node_modules` + `server.js` to runtime.
- For new endpoints follow the established pattern: add route, use `async/await`, catch errors and `console.error(err)` then respond with a 500 JSON `{ error: 'DB error' }`.
- Use existing env var names; add new configuration via environment variables (and document them in `Readme.md`).

# Files to reference when coding or debugging
- `server.js` — routes, DB init, env var names, and error messages.
- `dockerfile` — multi-stage build and non-root runtime user.
- `docker-compose.yml` — service names, healthchecks, `depends_on` and ports.
- `troubleshoot.md` — pragmatic fixes for common Docker/DB issues.
- `Readme.md` — quick run/test commands; use as canonical examples for CI/dev tasks.

# PR/commit guidance for AI agents
- Make focused commits, update `Readme.md` when changing run/dev commands.
- If you change dependencies, ensure `package-lock.json` is updated and included so the Docker build works consistently.

---
If anything here is unclear or you want additional examples (e.g., a CONTRIBUTING snippet, sample healthcheck tests, or simple DB migration notes), tell me which section to expand.
