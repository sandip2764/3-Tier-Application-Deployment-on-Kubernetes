# Starter Assets

These starter assets provide the application configuration and static/mock code for the 3-tier Kubernetes deployment **without requiring a custom Dockerfile or container image build**.

## Public Container Images Used
- **Database Tier**: `postgres:16-alpine`
- **Backend Tier**: `python:3.12-alpine` (runs `backend/server.py` mounted via ConfigMap)
- **Frontend Tier**: `nginx:alpine` (serves `frontend/index.html` and proxies `/api` using `frontend/nginx.conf` mounted via ConfigMap)

## Files
- `backend/server.py` — Lightweight standard-library HTTP server exposing `/health` (for liveness/readiness probes) and `/api` (reports pod hostname, database environment configuration, and TCP reachability to PostgreSQL port `5432`).
- `frontend/index.html` — Minimal web UI that calls `/api` to demonstrate end-to-end routing.
- `frontend/nginx.conf` — Reference Nginx configuration routing `/` to static HTML and `/api` to the backend service.

> Note: The Helm chart under `../three-tier-app` embeds templated equivalents in its ConfigMaps so the chart stays self-contained for `helm install` and `helm package` regardless of release name.
