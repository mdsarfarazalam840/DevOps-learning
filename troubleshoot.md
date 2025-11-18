# Docker Compose Troubleshooting Guide

## Issue 1: NPM Installation Failure During Docker Build
**Problem:** Docker Compose build was failing with error: npm cannot install because `package-lock.json` is not present locally.

**Solution:** Run `npm install` locally to generate `package-lock.json`, then commit it to the repository. This file should be included in the Docker build context to ensure consistent dependency installation.

---

## Issue 2: Application Container Cannot Connect to PostgreSQL
**Problem:** Application server fails to connect to PostgreSQL because the app container starts before the database is ready, resulting in connection errors.

**Solution:** Add a health check to the PostgreSQL service in `docker-compose.yml` and use `depends_on` with the `condition: service_healthy` option in the app service. This ensures the application container only starts after PostgreSQL is fully initialized and healthy.

---

## Issue 3: DB Initialization Failed - Container Networking Issue
**Problem:** When running containers individually with `docker run`, the app container cannot reach the PostgreSQL container despite correct environment variables, resulting in "DB init failed" error.

**Solution:** Docker containers need to be on the same custom network to communicate by service name. Follow these steps:

1. **Create a custom Docker network:**
    ```bash
    docker network create my-network
    ```

2. **Run PostgreSQL container on the network:**
    ```bash
    docker run -d --name db --network my-network \
      -e POSTGRES_USER=postgres \
      -e POSTGRES_PASSWORD=postgres \
      -e POSTGRES_DB=testdb \
      postgres:15-alpine
    ```

3. **Run application container on the same network with service name as host:**
    ```bash
    docker run --rm -p 3000:3000 --network my-network \
      -e PGHOST=db \
      -e PGUSER=postgres \
      -e PGPASSWORD=postgres \
      -e PGDATABASE=testdb \
      -e PGPORT=5432 \
      ajaysin/node-docker-app:1.0.0
    ```

**Key Point:** Both containers must be on the same custom network. The `PGHOST=db` uses the container name for DNS resolution, which only works within the same Docker network.