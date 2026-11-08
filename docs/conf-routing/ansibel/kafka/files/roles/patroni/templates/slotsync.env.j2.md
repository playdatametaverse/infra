# roles/patroni/templates/slotsync.env.j2

- 대응 소스: `srcs/ansible/roles/patroni/templates/slotsync.env.j2`
- [소스 파일](../../../../../../../../srcs/ansible/roles/patroni/templates/slotsync.env.j2)

## 역할·입력·처리

Patroni 로컬 REST 주소, PostgreSQL Unix socket·포트·사용자·postgres DB, 버전별 psql 경로와 허용 슬롯 목록을 제공한다. PostgreSQL 서비스 사용자로 peer 인증하며 비밀번호를 복사하지 않는다. configure에서 소유자 전용 0600으로 배포한다.
