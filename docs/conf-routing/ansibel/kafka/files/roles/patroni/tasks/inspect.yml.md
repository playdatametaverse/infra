# roles/patroni/tasks/inspect.yml

기존 PostgreSQL 상태 검사의 파일별 라우팅 문서다.

- 대응 소스: `srcs/ansible/roles/patroni/tasks/inspect.yml`
- [소스 파일](../../../../../../../../srcs/ansible/roles/patroni/tasks/inspect.yml) · [묶음 README](../../../../README.md)

## 역할

기존 데이터와 관리 기록의 소유·일관성을 확인한다.

## 입력·기본값

데이터 경로, PG_VERSION, cluster-manifest.json, initialized.json, Patroni 설정·디렉터리·서비스 unit.

## 처리와 연결

파일·디렉터리 형식과 심볼릭 링크를 검사하고 realpath로 데이터·설정의 상위 경로까지 대조한다. 관리 기록 없는 비어 있지 않은 설정 디렉터리와 등록된 Patroni 서비스를 거부한다.

비어 있지 않은 불완전 데이터 경로를 거부하고 실제 PG_VERSION의 major 버전·manifest·기존 계정 정보를 대조한다. 기존 DB는 pg_controldata의 system identifier를 읽어 initialized.json과 비교하고 DCS 검사에 필요한 식별자를 보존한다.

## 확인할 조건

기록 없는 기존 DB, 데이터 유실, 식별 설정이나 운영 인증정보 변경을 자동 채택하지 않는다. 삭제·덤프·복구는 별도 절차다.
