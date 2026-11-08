# roles/patroni/files/standby-slots-sync

- 대응 소스: `srcs/ansible/roles/patroni/files/standby-slots-sync`
- [소스 파일](../../../../../../../../srcs/ansible/roles/patroni/files/standby-slots-sync)

## 역할·입력·처리

2026-11-08 홈서버 .202에서 읽은 실행 파일을 그대로 보존했다. SHA256: `70195e14a8fa21dc4d0d1fdd3fe84fde44bf4d3b05dd0aac3d10ae11ae8531da`.

환경 입력은 PATRONI_REST_URL, PSQL, libpq PGHOST/PGPORT/PGUSER/PGDATABASE, STALE_SLOT_ALLOW다. Primary는 streaming 물리 슬롯을 조회해 synchronized_standby_slots가 다를 때만 ALTER SYSTEM과 reload를 실행한다. Standby는 허용 목록 중 logical·failover·not synced·inactive 조건을 모두 만족한 슬롯만 삭제한다. `--drain-logical`은 Primary의 허용 목록에 있는 논리 슬롯 walsender만 종료한다. physical 연결은 대상이 아니다. `--every`는 반복 실행이며 일반 Patroni callback 인자는 무시한다.

빈 허용 목록은 슬롯 정리·종료를 생략하고, 잘못된 이름은 거부한다. DB·publication·논리 슬롯을 새로 만들지 않는다. 배포 시 configure의 bash -n 검사, 오프라인 모의 분기 검사와 실제 서버에서 읽은 해시 대조로 검증했다. 실제 슬롯 삭제·장애 전환 시험은 수행하지 않았다.
