# ansible/monitoring.yml

[소스](../../../../../srcs/aws/ansible/monitoring.yml) · [AWS 목록](../../README.md)

preflight 후 bastion:nginx:kubernetes 전체에 node_exporter 역할을 적용한다. 예제 기준 기본 EC2 6대이며 선택 DB·홈서버는 제외한다.

실제 AWS 적용과 .206 수집은 미검증이다. 실행 조건은 AWS Ansible README, 검증 범위는 exporter 검증 기록을 따른다.
