# roles/postgresql/tasks/inspect.yml

기존 PostgreSQL 설치 상태를 읽는 파일별 문서다.

- 대응 소스: `srcs/ansible/roles/postgresql/tasks/inspect.yml`
- [소스 파일](../../../../../../../../srcs/ansible/roles/postgresql/tasks/inspect.yml) · [묶음 README](../../../../README.md) · [파일 지도](../../../../../../../ansinle/kafka-files.md)

## 역할

배포판 관리 클러스터나 다른 PostgreSQL 판을 새 Patroni 구성으로 자동 변경하는 것을 막는다.

## 입력·기본값

PostgreSQL 주 버전·세부 버전·바이너리 경로, `/usr/bin/pg_lsclusters`, `dpkg-query`를 사용한다.

## 처리와 연결

pg_lsclusters가 있으면 등록된 클러스터가 없는지 확인한다. 서버·클라이언트 패키지의 설치 상태와 판을 조회하고 없는 패키지만 `postgresql_missing_packages`로 정리한다. 바이너리는 있는데 대응 패키지가 없으면 수동 설치를 보호하기 위해 중단한다.

## 확인할 조건

서로 다른 버전, 설치 미완료 패키지, 기존 배포판 클러스터는 별도 정리·이전 절차가 필요하다. Patroni가 직접 관리하는 데이터의 식별자·기록 검사는 상위 흐름에서 별도로 수행한다. 조회 명령은 changed=false이며 데이터를 삭제하거나 서비스를 정지하지 않는다.
