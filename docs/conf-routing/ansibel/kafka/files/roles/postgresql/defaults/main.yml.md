# roles/postgresql/defaults/main.yml

PostgreSQL 패키지 역할의 기본 입력을 설명한다.

- 대응 소스: `srcs/ansible/roles/postgresql/defaults/main.yml`
- [소스 파일](../../../../../../../../srcs/ansible/roles/postgresql/defaults/main.yml) · [묶음 README](../../../../README.md) · [파일 지도](../../../../../../../ansinle/kafka-files.md)

## 역할

전달 자료의 PostgreSQL 18.6과 실행 계정·Linux 경로·PGDG 저장소를 변수로 제공한다. IP·Kafka 배치를 넣지 않는다.

## 입력·기본값

`postgresql_version`은 `18.6`, `postgresql_major_version`은 `18`이다. 실행 사용자·그룹은 `postgres`, 데이터는 `/var/lib/postgresql/18/patroni`, 바이너리는 `/usr/lib/postgresql/18/bin`, 설정은 `/etc/patroni`, 로그는 `/var/log/postgresql`이다. 버전을 바꾸면 버전이 포함된 경로도 함께 계산된다.

PGDG HTTPS 저장소와 ASCII 서명 키 경로, 공식 키 지문 `B97B0AFCAA1A47F044F244A07FCC7D46ACCC4CF8`을 지정한다. [PGDG Ubuntu 설치 문서](https://www.postgresql.org/download/linux/ubuntu/)를 기준으로 한다.

## 처리와 연결

validate·inspect·install 작업이 입력을 읽는다. 환경 인벤토리에서 값을 덮어쓸 수 있다.

## 확인할 조건

운영 중 버전·데이터 경로 변경은 이 기본값 수정만으로 이전되지 않는다. 비밀번호·DB 계정 권한·Patroni 복제 정책은 이 파일의 책임이 아니다.
