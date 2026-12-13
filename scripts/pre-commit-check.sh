#!/usr/bin/env bash
set -euo pipefail

echo "==> Scanning staged files for accidental .tfstate or .tfvars secrets..."
if git diff --cached --name-only | grep -E '(\.tfstate|\.tfvars$|\.pem$|\.key$)'; then
  echo "ERROR: Sensitive state/variable/key file staged for commit."
  exit 1
fi

terraform fmt -check -recursive
echo "==> Pre-commit checks passed."
