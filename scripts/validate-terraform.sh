#!/usr/bin/env bash
set -euo pipefail

TARGET_DIR="${1:-environments/dev}"

echo "==> Checking Terraform formatting across repository..."
terraform fmt -check -recursive

echo "==> Validating module configuration in ${TARGET_DIR}..."
pushd "${TARGET_DIR}" >/dev/null
terraform init -backend=false -input=false
terraform validate
popd >/dev/null

if command -v tflint >/dev/null 2>&1; then
  echo "==> Running tflint..."
  tflint --recursive
fi

echo "==> Validation completed cleanly."
