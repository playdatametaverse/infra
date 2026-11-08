#!/usr/bin/env bash
set -euo pipefail

cd -- "$(dirname -- "${BASH_SOURCE[0]}")"
export ANSIBLE_CONFIG="$PWD/ansible.cfg"
runner="$HOME/.cache/aws-ansible-import-check/bin/ansible-playbook"

"$runner" edge.yml
"$runner" verify-edge.yml
"$runner" monitoring.yml
"$runner" verify-monitoring.yml
"$runner" kubernetes.yml
"$runner" verify-kubernetes.yml
