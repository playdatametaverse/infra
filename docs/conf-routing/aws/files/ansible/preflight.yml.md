# ansible/preflight.yml

[소스](../../../../../srcs/aws/ansible/preflight.yml) · [AWS 목록](../../README.md)

첫 play는 bastion, 다음 play는 private_nodes를 검사한다. any_errors_fatal로 배스천 실패 시 후속 실행을 중단한다. 작업 목록은 YAML anchor로 재사용한다.

wait_for_connection으로 SSH·Python 연결을 확인하고 setup으로 최소 OS 정보를 읽는다. Ubuntu 24.04를 요구하며 become으로 id -u 결과가 0인지 검사한다. command는 changed_when=false이며 설치 역할·설정 변경을 호출하지 않는다. --check도 연결과 id 확인을 수행한다.

실제 실행에는 SSH 접속·임시 모듈 전송이 필요하다. --syntax-check·--list-hosts는 접속하지 않는다. 점검 성공이 방화벽·Kubernetes·WireGuard·S3 인증의 완료를 의미하지 않는다. [검증 기록](../../../../aws/ansible-reuse.md)을 따른다.
