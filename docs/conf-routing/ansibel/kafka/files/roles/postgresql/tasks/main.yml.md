# roles/postgresql/tasks/main.yml

PostgreSQL 패키지 준비 작업의 연결 문서다.

- 대응 소스: `srcs/ansible/roles/postgresql/tasks/main.yml`
- [소스 파일](../../../../../../../../srcs/ansible/roles/postgresql/tasks/main.yml) · [묶음 README](../../../../README.md) · [파일 지도](../../../../../../../ansinle/kafka-files.md)

## 역할

PostgreSQL의 패키지와 경로를 준비한다. 클러스터 초기화·복제·기동은 Patroni가 맡는다.

## 입력·기본값

PostgreSQL 역할 기본 변수, 대상 Ubuntu 팩트, 관리자 권한을 사용한다.

## 처리와 연결

validate.yml → inspect.yml → install.yml 순서다. 상위 구축 흐름이 사전 검사를 마쳤다면 install.yml을 직접 연결해 검사를 반복하지 않는다.

## 확인할 조건

기존 Patroni 데이터·클러스터 기록 검사는 상위 클러스터 사전 검사에서 별도로 수행해야 한다. 이 역할만 호출하는 것은 전체 PostgreSQL 클러스터 구축이나 기존 데이터 인계가 아니다.
