#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "${BASH_SOURCE[0]}")/terraform"
tf="${TF_BIN:-terraform}"
action="${1:-plan}"
case "$action" in plan|apply|inventory|destroy-plan) ;; *) echo 'Usage: bash run-terraform.sh [plan|apply|inventory|destroy-plan]' >&2; exit 2 ;; esac
[[ -f backend.local.hcl && -f terraform.tfvars ]] || { echo 'Prepare backend.local.hcl and terraform.tfvars from their examples.' >&2; exit 1; }
# The optional stack must never share the platform state key.
grep -Eq '^[[:space:]]*key[[:space:]]*=[[:space:]]*"metaverse/standalone-postgresql.tfstate"[[:space:]]*$' backend.local.hcl || {
  echo 'Use the dedicated metaverse/standalone-postgresql.tfstate backend key.' >&2; exit 1;
}
"$tf" init -input=false -backend-config=backend.local.hcl
"$tf" validate
case "$action" in
  plan) "$tf" plan -out=reviewed.tfplan ;;
  apply)
    [[ -f reviewed.tfplan ]] || { echo 'Run plan first.' >&2; exit 1; }
    "$tf" show -no-color reviewed.tfplan
    read -r -p 'Apply this reviewed DB plan? Type apply: ' answer
    [[ "$answer" == apply ]] || exit 1
    "$tf" apply reviewed.tfplan
    "$tf" output -raw ansible_inventory > ../ansible/inventory/hosts.local.yml.tmp
    mv -- ../ansible/inventory/hosts.local.yml.tmp ../ansible/inventory/hosts.local.yml
    ;;
  inventory)
    "$tf" output -raw ansible_inventory > ../ansible/inventory/hosts.local.yml.tmp
    mv -- ../ansible/inventory/hosts.local.yml.tmp ../ansible/inventory/hosts.local.yml
    ;;
  destroy-plan)
    "$tf" plan -destroy -out=destroy.tfplan
    ;;
esac
