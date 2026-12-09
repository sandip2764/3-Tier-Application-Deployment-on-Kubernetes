# 3-Tier Application Deployment on Kubernetes

Helm chart (`three-tier-app`) deploying a 3-tier architecture (Frontend, Backend, PostgreSQL) with Ingress routing and NetworkPolicy isolation.

## Project Structure

- `starter-assets/` — Standalone public-image starter configs (`python:3.12-alpine` backend server, `nginx:alpine` frontend HTML & proxy config; no custom Dockerfile or image build required).
- `three-tier-app/` — Self-contained Helm chart:
  - **Data Tier**: PostgreSQL `Deployment` (`postgres:16-alpine`), `PersistentVolumeClaim` (default StorageClass), `Secret`, and `ClusterIP` `Service` on port `5432`.
  - **Backend Tier**: 2-replica `Deployment` (`python:3.12-alpine`) with DB Secret env vars, CPU/memory requests & limits, `/health` readiness/liveness probes, and `ClusterIP` `Service` on port `8080`.
  - **Frontend Tier**: 2-replica `Deployment` (`nginx:alpine`) proxying `/api` to the backend service, plus `ClusterIP` (or configurable `NodePort`) `Service`.
  - **Ingress**: Routes `/api` to backend and `/` to frontend.
  - **Network Security**: `NetworkPolicy` restricting PostgreSQL port `5432` ingress strictly to pods labeled `role: backend`.

## Prerequisites

- Local Kubernetes cluster (`minikube`, `kind`, or Docker Desktop Kubernetes)
- `kubectl` and `helm` v3+
- An Ingress controller (e.g., `minikube addons enable ingress`)
- A NetworkPolicy-capable CNI (e.g., `minikube start --cni=calico` or Cilium) to enforce the `NetworkPolicy`

## Setup & Deployment

```bash
# 1. Lint and install the Helm chart
helm lint ./three-tier-app
helm install my-app ./three-tier-app -n three-tire-app-ns --create-namespace

# 2. Verify all resources are running
kubectl get pods -n three-tire-app-ns -l app.kubernetes.io/instance=my-app
kubectl get svc,pvc,ingress,networkpolicy -n three-tire-app-ns -l app.kubernetes.io/instance=my-app
```

## Verify the Application

### Option A: Via Ingress
```bash
# Minikube (or use http://localhost on Docker Desktop Ingress)
INGRESS_IP=$(minikube ip)

# Frontend HTML (/)
curl -i http://$INGRESS_IP/

# Backend API (/api) — confirms DB env vars and TCP reachability to PostgreSQL
curl -s http://$INGRESS_IP/api
```

### Option B: Via Port-Forward (works even without an Ingress controller)
```bash
kubectl port-forward svc/my-app-three-tier-app-frontend -n three-tire-app-ns 8080:80 &
curl -i http://localhost:8080/
curl -s http://localhost:8080/api
```

## Verify the Database NetworkPolicy

The `NetworkPolicy` (`my-app-three-tier-app-postgres-allow-backend`) allows TCP `5432` only from pods with `role: backend` and blocks `role: frontend` pods.

```bash
# 1. Backend pod -> PostgreSQL:5432 (should SUCCEED)
kubectl exec deploy/my-app-three-tier-app-backend -n three-tire-app-ns -- \
  nc -zv -w 3 my-app-three-tier-app-postgres 5432

# 2. Frontend pod -> PostgreSQL:5432 (should TIME OUT / FAIL)
kubectl exec deploy/my-app-three-tier-app-frontend -n three-tire-app-ns -- \
  nc -zv -w 3 my-app-three-tier-app-postgres 5432
```

Expected output:
- Backend pod: `my-app-three-tier-app-postgres (...:5432) open`
- Frontend pod: `nc: my-app-three-tier-app-postgres (...:5432): Operation timed out` (exit code `1`)

## Cleanup

```bash
helm uninstall my-app -n three-tire-app-ns 
```
