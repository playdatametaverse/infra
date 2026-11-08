# ansible/run-ansible.sh

[소스](../../../../../srcs/aws/ansible/run-ansible.sh) · [AWS 목록](../../README.md)

WSL Bash에서 여섯 플레이북을 순서대로 실행하는 래퍼다. 스크립트가 있는 폴더로 이동하고 ANSIBLE_CONFIG를 해당 ansible.cfg로 지정한다. 실행 파일은 기존 `$HOME/.cache/aws-ansible-import-check/bin/ansible-playbook`을 사용한다.

실행 순서는 edge.yml → verify-edge.yml → monitoring.yml → verify-monitoring.yml → kubernetes.yml → verify-kubernetes.yml이다. set -euo pipefail로 실패 시 즉시 중단하며 뒤 플레이북을 실행하지 않는다. 별도 인자는 받지 않는다. Terraform 실행·인벤토리 갱신·제어 PC 도구 자동 설치·홈서버 배포는 하지 않는다.

실행: `bash /mnt/c/database/srcs/aws/ansible/run-ansible.sh`. 새 EC2를 만들었으면 hosts.local.yml의 IP를 먼저 갱신한다.
