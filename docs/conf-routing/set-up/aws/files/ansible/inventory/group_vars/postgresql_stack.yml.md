# ansible/inventory/group_vars/postgresql_stack.yml

- 대응 소스: `srcs/set-up/aws/ansible/inventory/group_vars/postgresql_stack.yml`
- [소스 파일](../../../../../../../../srcs/set-up/aws/ansible/inventory/group_vars/postgresql_stack.yml)

실제 홈서버 정책을 AWS 주소·포트·데이터 경로에 맞춘다. 연결 상한 200·슬롯 동기화·loopback HAProxy를 유지하고 samenet은 제외한다.

이 파일의 정적 검증과 실제 배포 결과는 별개다. 실행 상태는 작업 폴더의 validation.md를 확인한다.
