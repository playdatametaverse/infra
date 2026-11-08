# ansible/roles/node_exporter/tasks/main.yml

[소스](../../../../../../../../srcs/aws/ansible/roles/node_exporter/tasks/main.yml) · [AWS 목록](../../../../../README.md)

Ubuntu 24.04·로컬 사설/loopback 주소·9105를 검사하고 배포판 prometheus-node-exporter를 설치한다. 최초 자동 시작과 권장 부가 패키지를 막고 systemd override로 실행 인자를 관리한다. 기존 ARGS 대신 ExecStart가 적용된다. 설정/설치 변경 시 재시작하고 자동 시작·HTTP 응답을 확인한다. Terraform·방화벽·Spark는 변경하지 않는다.

실제 AWS 적용과 .206 수집은 미검증이다. 실행 조건은 AWS Ansible README, 검증 범위는 exporter 검증 기록을 따른다.
