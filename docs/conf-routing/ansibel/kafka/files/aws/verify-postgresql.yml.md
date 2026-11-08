# aws/verify-postgresql.yml

AWS DB 조회 진입점의 파일별 라우팅 문서다.

- 대응 소스: `srcs/ansible/aws/verify-postgresql.yml`
- [소스 파일](../../../../../../srcs/ansible/aws/verify-postgresql.yml) · [묶음 README](../../README.md)

## 역할

AWS 인벤토리로 공통 조회 전용 검증을 호출한다.

## 입력·기본값

실제 EC2 주소와 접속 정보·DB 비밀번호.

## 처리와 연결

`../playbooks/verify-postgresql.yml`을 import한다.

## 확인할 조건

패키지 설치·설정 적용·재시작을 하지 않는다.
