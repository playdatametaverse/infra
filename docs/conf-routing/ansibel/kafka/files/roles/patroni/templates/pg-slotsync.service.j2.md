# roles/patroni/templates/pg-slotsync.service.j2

- 대응 소스: `srcs/ansible/roles/patroni/templates/pg-slotsync.service.j2`
- [소스 파일](../../../../../../../../srcs/ansible/roles/patroni/templates/pg-slotsync.service.j2)

## 역할·입력·처리

`pg-slotsync.service`를 만든다. network-online과 Patroni 이후 PostgreSQL 서비스 사용자로 wrapper를 `--every {{ patroni_slotsync_interval }}` 실행한다. Restart=always, RestartSec=2, 시작 제한 300초/5회다. Patroni service 단계가 unit을 활성화하고 변경 대기 기록에 따라 재시작한다.
