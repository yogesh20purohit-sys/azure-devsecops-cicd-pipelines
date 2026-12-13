# Azure DevSecOps CI/CD Pipelines

[![GitHub Actions](https://img.shields.io/badge/GitHub%20Actions-OIDC%20Secured-2088FF?logo=githubactions&logoColor=white)](https://docs.github.com/actions)
[![Azure Pipelines](https://img.shields.io/badge/Azure%20Pipelines-Multi--Stage-0078D7?logo=azuredevops&logoColor=white)](https://azure.microsoft.com/services/devops/pipelines/)
[![Checkov](https://img.shields.io/badge/Policy%20Scan-Checkov%20%2B%20tfsec-00C853)](https://www.checkov.io/)
[![License: MIT](https://img.shields.io/badge/License-MIT-green.svg)](./LICENSE)

Reusable, multi-stage **DevSecOps CI/CD pipeline templates** for **GitHub Actions** and **Azure DevOps**, featuring zero-secret **OIDC Workload Identity Federation**, automated IaC validation, SAST/policy-as-code scanning, FinOps cost estimation, gated deployments, and scheduled drift detection.

---

## Pipeline Architecture & Gates

```mermaid
flowchart LR
    PR["Pull Request / Commit"] --> Val["1. Validate (fmt + validate + tflint)"]
    Val --> Sec["2. Security Scan (Checkov + tfsec + Gitleaks)"]
    Sec --> Cost["3. Cost Estimation (Infracost Diff)"]
    Cost --> Gate{"Manual Prod Approval"}
    Gate --> Apply["4. Apply (OIDC Auth + State Lock)"]
    Apply --> Drift["5. Scheduled Drift Detection (Cron)"]
```

---

## Repository Structure

```text
azure-devsecops-cicd-pipelines/
├── .github/
│   └── workflows/
│       └── terraform-devsecops.yml
├── azure-pipelines/
│   ├── templates/
│   │   └── security-scan.yml
│   └── azure-pipelines-iac.yml
├── scripts/
│   ├── check-drift.ps1
│   ├── pre-commit-check.sh
│   └── validate-terraform.sh
├── .gitignore
├── LICENSE
└── README.md
```

---

## Pipeline Stages Overview

| Stage | Tools Used | Gate Behavior |
| :--- | :--- | :--- |
| **Validate** | `terraform fmt`, `terraform validate`, `tflint` | Fails build on formatting or syntax errors |
| **Security Scan** | `Checkov`, `tfsec`, `Trivy`, `Gitleaks` | Uploads SARIF to Security tab; blocks Critical/High findings |
| **Cost Estimation** | `Infracost` | Posts monthly delta breakdown directly on Pull Request |
| **Apply** | `Terraform` + `Azure OIDC` | Runs only on `main` with required environment approvers |
| **Drift Detection** | `terraform plan -detailed-exitcode` | Scheduled daily; raises alert if live Azure state diverges |

---

## Quick Start

```bash
# Run local pre-commit validation before opening a PR
chmod +x scripts/validate-terraform.sh scripts/pre-commit-check.sh
./scripts/validate-terraform.sh environments/dev

# Run drift check locally using Azure CLI OIDC/session
pwsh -File scripts/check-drift.ps1 -EnvironmentPath "environments/prod"
```
