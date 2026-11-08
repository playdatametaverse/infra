# playbooks/postgresql-preflight.yml

PostgreSQL 전체 사전 검사의 파일별 라우팅 문서다.

- 대응 소스: `srcs/ansible/playbooks/postgresql-preflight.yml`
- [소스 파일](../../../../../../srcs/ansible/playbooks/postgresql-preflight.yml) · [묶음 README](../../README.md)

## 역할

서비스를 변경하기 전에 전체 대상의 입력·실행 환경·기존 상태를 검사한다.

## 입력·기본값

postgresql3대, etcd3대, haproxy1대 이상, 실제 SSH 입력, 각 역할 변수.

## 처리와 연결

접속 전 변수 검사 → setup → etcd 이름·데이터 경로·광고 주소와 포트의 fact 준비 → PostgreSQL 패키지 검사 → Patroni 구성 준비·데이터 검사 → Patroni 런타임 조회 → etcd 기존 상태 검사 → HAProxy 기존 설치 검사 순서다. Patroni가 다른 그룹의 etcd 접속값을 읽기 전에 etcd prepare를 마친다. 기존 DB가 하나라도 있으면 별도 PostgreSQL play에서 DCS의 initialize 값과 실제 DB 식별자를 추가 대조한다.

## 확인할 조건

부분 --limit를 거부한다. 역할 prepare는 비교용 fact를 만든다. 런타임은 install 작업을 `patroni_runtime_inspect_only: true`로 호출하므로 검사만 하고 설치 블록은 건너뛴다. 사전 검사에서 패키지·설정·데이터 파일을 설치하지 않는다.
