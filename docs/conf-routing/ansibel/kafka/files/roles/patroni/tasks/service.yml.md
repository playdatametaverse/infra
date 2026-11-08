# roles/patroni/tasks/service.yml

Patroni 기동과 로컬 설정 반영 단계의 파일별 라우팅 문서다.

- 대응 소스: `srcs/ansible/roles/patroni/tasks/service.yml`
- [소스 파일](../../../../../../../../srcs/ansible/roles/patroni/tasks/service.yml) · [묶음 README](../../../../README.md) · [파일 지도](../../../../../../../ansinle/kafka-files.md)

## 역할

서비스의 현재 실행 상태와 디스크에 보존한 `reload-required`를 확인해 시작 또는 HUP을 선택한다. PostgreSQL 프로세스의 재시작은 별도 순차 적용 단계에서 처리한다.

## 입력·출력

`patroni_config_dir`, `patroni_service_name`, `patroni_local_api`, `patroni_health_retries`, `patroni_health_delay`를 사용한다. 조회한 API 응답은 `patroni_node_status`에 보존한다.

## 처리와 연결

실행 중 서비스에 대기 기록이 있으면 systemd `reloaded`로 HUP을 보낸다. 서비스가 중지됐거나 등록 전 상태이면 `started`로 새 설정을 읽게 한다. 대기 기록이 없는 실행 중 서비스에는 `started`만 적용한다.

내부 API 주소의 `/patroni`가 HTTP 200과 `running` 또는 `streaming` 상태를 반환할 때까지 기다린다. 홈서버 기본값은 127.0.0.1:8008이며 수신 주소·포트가 달라지면 prepare의 계산값을 따른다. 시작·HUP과 API 확인이 모두 성공한 뒤에만 `reload-required`를 제거한다. 서비스 명령 또는 API 확인이 실패하면 기록이 남아 다음 실행이 설정 반영을 재시도한다.

## 검증·제약

대기 기록이 일반 파일인지 검사한다. 현재 실행의 템플릿 변경 여부만으로 HUP을 판단하지 않으므로, 이전 실행에서 설정 저장 후 중단된 경우도 재개한다. API 건강 응답은 전체 복제 상태 검사를 대신하지 않으며 후속 `health.yml`에서 클러스터를 확인한다.

## 현재 홈서버 반영 (2026-11-08)

Patroni API 정상 확인 뒤 활성화된 `pg-slotsync`를 시작한다. `slotsync-restart-required`가 있으면 재시작하고 성공 후 기록을 지운다. 실패 후 재실행도 대기 기록을 사용한다. 기능 변수를 false로 바꾸어도 기존 서비스를 삭제하거나 중지하지 않는다.
