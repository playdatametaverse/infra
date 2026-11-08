# roles/postgresql/tasks/install.yml

PostgreSQL 패키지와 경로 설치의 파일별 문서다.

- 대응 소스: `srcs/ansible/roles/postgresql/tasks/install.yml`
- [소스 파일](../../../../../../../../srcs/ansible/roles/postgresql/tasks/install.yml) · [묶음 README](../../../../README.md) · [파일 지도](../../../../../../../ansinle/kafka-files.md)

## 역할

Patroni가 사용할 PostgreSQL 서버·클라이언트와 계정·디렉터리를 준비한다.

## 입력·기본값

validate·inspect와 상위 데이터 보호 검사를 통과한 입력, `postgresql_missing_packages`, 관리자 권한이 필요하다.

## 처리와 연결

공통 관리 패키지 설치 → create_main_cluster=false → 공식 PGDG 서명 키 및 지문 확인 → noble-pgdg/amd64 저장소 → 없는 서버·클라이언트 패키지만 `18.6-*` 형식으로 설치 → 바이너리 버전 확인 → 배포판 postgresql.service 정지·비활성화·마스킹 → 실행 계정과 데이터·설정·로그 경로 준비 순서다.

APT의 `policy_rc_d=101`은 패키지의 자동 서비스 시작을 막고, NEEDRESTART_MODE=l은 설치 중 needrestart의 서비스 재시작을 피한다. [Ansible APT 문서](https://docs.ansible.com/projects/ansible/latest/collections/ansible/builtin/apt_module.html)와 [PGDG Ubuntu 설치 문서](https://www.postgresql.org/download/linux/ubuntu/)를 따른다.

## 확인할 조건

서버 패키지를 설치하기 전에 기본 main 클러스터의 자동 생성을 끈다. initdb·데이터 삭제·복제·Patroni 기동은 수행하지 않는다. 기존 같은 판의 패키지는 유지하며 운영 중 버전 변경은 별도 절차다. 패키지 저장소와 다운로드에 접근할 수 있어야 한다.

설정 디렉터리는 Patroni 구성 작업과 동일하게 PostgreSQL 실행 계정·그룹의 0700 권한으로 준비한다. 재실행 중 소유권을 root로 바꿔 실행 중인 Patroni의 설정·pgpass 접근을 끊지 않는다.
