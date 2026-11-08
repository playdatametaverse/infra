# roles/patroni/tasks/configure.yml

Patroni 설정 생성 단계의 파일별 라우팅 문서다.

- 대응 소스: `srcs/ansible/roles/patroni/tasks/configure.yml`
- [소스 파일](../../../../../../../../srcs/ansible/roles/patroni/tasks/configure.yml) · [묶음 README](../../../../README.md) · [파일 지도](../../../../../../../ansinle/kafka-files.md)

## 역할

사전 검사를 마친 노드에 클러스터 식별 기록, 비밀번호를 포함하는 Patroni 설정, systemd unit을 작성한다. 기존 DB가 있는 노드의 unit 변경은 자동 적용하지 않는다.

## 입력·생성 파일

`patroni_expected_manifest`, `patroni_had_database`, `patroni_config_dir`, `patroni_config_file`, `patroni_env_dir`, `patroni_service_name`, PostgreSQL 서비스 사용자·그룹을 사용한다. `patroni.yml.j2`와 `patroni.service.j2`를 생성하며, 설정 디렉터리에 `cluster-manifest.json`과 필요한 경우 `reload-required`를 기록한다.

## 처리와 연결

로컬 설정을 check mode로 미리 비교한 뒤 변경이 있으면 `reload-required`를 먼저 보존하고 실제 템플릿을 적용한다. 설정 비교와 적용은 `no_log`로 비밀값을 숨긴다. 실제 적용 전에 Patroni의 `--validate-config --ignore-listen-port` 검사를 실행한다.

설정 저장 이후 실행이 중단돼 다음 비교에서 변경이 없어도 기존 대기 기록은 남는다. 후속 `service.yml`이 이 기록을 기준으로 실행 중 서비스에 HUP을 보내거나 중지된 서비스를 시작하고, API 건강 확인이 끝난 뒤 기록을 제거한다.

## 검증·제약

기존 DB가 있을 때 unit 차이가 있으면 설정 반영 전에 실패한다. 대기 기록이 일반 파일이 아닌 경우도 거부한다. 이 단계 자체는 서비스를 시작·재시작하지 않는다.

## 현재 홈서버 반영 (2026-11-08)

슬롯 동기화 활성화 시 curl과 실행 도구·wrapper·환경 파일·systemd unit을 준비한다. check mode로 파일 차이를 비교하고 `slotsync-restart-required`를 먼저 기록한다. Bash 파일은 `bash -n` 검증 후 복사한다. 환경 파일에는 비밀번호를 넣지 않고 Unix socket peer 접속을 사용한다. 실제 서비스 시작은 service 단계가 담당한다.
