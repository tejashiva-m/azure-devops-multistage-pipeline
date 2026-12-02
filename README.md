# Azure DevOps — Multi-Stage Pipeline (DEV → QAR → STAGE → PROD)

A working Azure DevOps YAML pipeline that builds a small FastAPI app, tests
it, builds and pushes a container image, then deploys it stage by stage
through **DEV → QAR → STAGE → PROD**, with environment-specific configuration,
Terraform plan/apply per environment, deployment validation, and a rollback
path. It mirrors the multi-stage Azure DevOps YAML pipelines from my resume
(DEV, QAR, STAGE, PROD; variable groups; approval gates).

## Stack

- **Azure DevOps:** YAML pipelines, environments, variable groups, approvals
- **Terraform:** per-environment infra (`terraform/main.tf`, AzureRM)
- **Kubernetes:** AKS deployment manifest (`k8s/deployment.yaml`)
- **App:** Python 3.12, FastAPI, Docker, pytest

## Structure

```
.
├── azure-pipelines.yml          # Build stage + 4 deploy stages
├── templates/deploy.yml         # Shared deploy steps (Terraform, AKS, validation)
├── terraform/main.tf            # Per-environment resource group (backend stub)
├── k8s/deployment.yaml          # AKS Deployment with liveness/readiness probes
├── config/dev.yaml              # Environment-specific config (dev)
├── config/prod.yaml             # Environment-specific config (prod)
└── app/                         # Sample FastAPI app + tests + Dockerfile
    ├── main.py                  # GET / and GET /health
    ├── test_main.py
    ├── requirements.txt
    └── Dockerfile
```

## Setup in Azure DevOps (one-time)

1. Create variable groups `app-shared`, `app-dev`, `app-qar`, `app-stage`,
   `app-prod` with the variables named in `azure-pipelines.yml`
   (`imageRegistry`, `imageRepository`, `resourceGroup`, `aksCluster`,
   `aksNamespace`, `appName`).
2. Create environments `dev`, `qar`, `stage`, `prod`. Add a **manual
   approval** check on `prod`.
3. Create service connections `azure-rm` (ARM) and `acr` (container registry).
4. Fill in the Terraform backend block in `terraform/main.tf`.

## Run the app locally

```bash
cd app
pip install -r requirements.txt
uvicorn main:app --reload
# http://localhost:8000/health  -> {"status": "ok", ...}
pytest test_main.py -v
```

## Deployment validation & rollback

- After each deploy the pipeline polls `/health` for up to 5 minutes; the
  stage fails if it never returns `{"status": "ok"}`.
- **Rollback:** the previous ReplicaSet stays available, so roll back with
  `kubectl rollout undo deployment/multistage-demo -n <namespace>`, then
  re-run the pipeline from the last good build.

## What it proves (vs. my resume)

- **Multi-stage YAML pipelines** with variable groups, approval gates and
  environment-specific configuration — the DentaQuest / OCC pattern.
- **Terraform plan/apply inside CI/CD**, with a remote-state backend stub.
- **AKS deployment** with health probes and a validation gate — the same
  deploy → validate → rollback loop used for production releases.
