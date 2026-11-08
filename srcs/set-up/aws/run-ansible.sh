#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "${BASH_SOURCE[0]}")/ansible"
export ANSIBLE_CONFIG="$PWD/ansible.cfg"
runner="${ANSIBLE_PLAYBOOK:-ansible-playbook}"
action="${1:-apply}"
shift || true
case "$action" in apply) play=site.yml ;; verify) play=verify.yml ;; *) echo 'Usage: bash run-ansible.sh [apply|verify] [extra ansible options]' >&2; exit 2 ;; esac
[[ -f inventory/hosts.local.yml && -f inventory/secrets.local.yml ]] || {
  echo 'Export the Terraform inventory and prepare inventory/secrets.local.yml first.' >&2; exit 1;
}
ssh-add -l >/dev/null || { echo 'Load the EC2 private key into ssh-agent for ProxyJump first.' >&2; exit 1; }
"$runner" "$play" -e @inventory/secrets.local.yml --syntax-check "$@"
"$runner" "$play" -e @inventory/secrets.local.yml "$@"
