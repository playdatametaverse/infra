# aws/postgresql.yml

AWS DB 구축 진입점의 파일별 라우팅 문서다.

- 대응 소스: `srcs/ansible/aws/postgresql.yml`
- [소스 파일](../../../../../../srcs/ansible/aws/postgresql.yml) · [묶음 README](../../README.md)

## 역할

AWS 인벤토리로 공통 구축을 호출한다.

## 입력·기본값

aws/ansible.cfg와 AWS 환경 변수.

## 처리와 연결

`../playbooks/postgresql.yml`을 import한다.

## 확인할 조건

홈서버의 DB 데이터를 이전하거나 두 환경을 단일 클러스터로 묶지 않는다.
