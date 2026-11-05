# home-server/postgresql.yml

홈서버 DB 구축 진입점의 파일별 라우팅 문서다.

- 대응 소스: `srcs/ansible/home-server/postgresql.yml`
- [소스 파일](../../../../../../srcs/ansible/home-server/postgresql.yml) · [묶음 README](../../README.md)

## 역할

환경 폴더에서 공통 DB 구축 절차를 호출한다.

## 입력·기본값

home-server/ansible.cfg와 홈서버 인벤토리.

## 처리와 연결

`../playbooks/postgresql.yml`을 import한다.

## 확인할 조건

PostgreSQL 패키지뿐 아니라 Patroni·etcd·HAProxy를 함께 구성한다.
