# roles/postgresql/tasks/validate.yml

PostgreSQL 패키지 입력 검사의 파일별 문서다.

- 대응 소스: `srcs/ansible/roles/postgresql/tasks/validate.yml`
- [소스 파일](../../../../../../../../srcs/ansible/roles/postgresql/tasks/validate.yml) · [묶음 README](../../../../README.md) · [파일 지도](../../../../../../../ansinle/kafka-files.md)

## 역할

서버 변경 전에 대상 OS·버전·실행 계정·경로 입력을 검사한다.

## 입력·기본값

Ubuntu 24.04/noble, x86_64, systemd 팩트와 PostgreSQL 역할 기본 변수를 사용한다.

## 처리와 연결

OS·아키텍처 확인 → 주 버전과 세부 버전의 관계 → 사용자·그룹·PGDG HTTPS 주소·키 지문 → PGDG 표준 실행 파일 경로 → Linux 절대 경로와 데이터/설정/로그 분리 조건을 검사한다.

## 확인할 조건

`/mnt/` 아래 경로, 루트·상위 공용 경로, `..` 경로 요소, root 실행 계정은 거부한다. 이 검사는 패키지 설치 가능성이나 실제 파일시스템의 여유 공간을 증명하지 않는다.

PGDG 패키지는 실행 파일을 `/usr/lib/postgresql/<major>/bin`에 설치하므로 `postgresql_bin_dir`도 이 표준 경로만 허용한다. 데이터·설정·로그 경로는 변경할 수 있다. 설정과 로그 경로는 서로 같거나 어느 한쪽이 다른 쪽 아래에 있을 수 없으며, 데이터 디렉터리 내부에도 설정·로그를 두지 않는다.
