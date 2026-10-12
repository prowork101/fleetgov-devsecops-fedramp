# FleetGov

A defense-technology **demonstration** dashboard for simulated aircraft fleet readiness and maintenance work orders. No real military data or systems are used.

## Features
- Responsive aircraft readiness dashboard, sector distribution, inventory search and status filtering
- Synthetic C-130J, KC-46A and C-17A inventory
- API-key-protected maintenance work order creation, listing, status changes and deletion
- FastAPI health and readiness endpoints
- Docker image, automated unit tests and a 10-stage GitLab DevSecOps pipeline

## Run locally

```bash
python -m venv .venv
source .venv/bin/activate  # Windows PowerShell: .venv\Scripts\Activate.ps1
pip install -r requirements.txt
export FLEETGOV_API_KEY='change-this-for-local-demo'  # PowerShell: $env:FLEETGOV_API_KEY='change-this-for-local-demo'
uvicorn app.main:app --reload
```

Open **http://localhost:8000**. The dashboard can be viewed without an API key. To create a work order, click **New Work Order** and enter the same API key you configured for the server.

## Docker

```bash
docker build -t fleetgov .
docker run --rm -p 8000:8000 -e FLEETGOV_API_KEY='change-this-for-local-demo' fleetgov
```

## Tests

```bash
pip install -r requirements-dev.txt
pytest -q
```

## API
- `GET /health`, `GET /ready`, `GET /api/aircraft`, `GET /api/summary`
- `GET /api/work-orders`, `POST /api/work-orders`, `PATCH /api/work-orders/{id}`, `DELETE /api/work-orders/{id}` require `X-API-Key`.

## DevSecOps

The included `.gitlab-ci.yml` retains the agreed 10 stages: validate, lint, unit_test, scan, build, security, test, verify, compliance, deploy. The scanner and cloud integrations require GitLab variables, AWS ECS resources, SonarQube configuration and runner permissions. Review and test the pipeline before using it. Terraform is a scaffold, not an automatic replacement for existing state.

**Important:** FleetGov is a portfolio demo. Aircraft data is hardcoded and work orders are stored in memory (lost on restart, not shared across replicas). The dashboard's public synthetic fleet data and its API-key-based maintenance demo are **not** a production-grade identity or authorization architecture. A real deployment would require persistent storage, identity federation, per-role authorization, TLS, audit logging, secure secrets handling, and an assessed security boundary. The GitLab pipeline and AWS integrations have not been executed end-to-end.
