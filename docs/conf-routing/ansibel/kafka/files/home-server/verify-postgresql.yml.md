# home-server/verify-postgresql.yml

홈서버 DB 조회 진입점의 파일별 라우팅 문서다.

- 대응 소스: `srcs/ansible/home-server/verify-postgresql.yml`
- [소스 파일](../../../../../../srcs/ansible/home-server/verify-postgresql.yml) · [묶음 README](../../README.md)

## 역할

홈서버 환경으로 공통 조회 전용 검증을 실행한다.

## 입력·기본값

실제 비밀번호·허용 CIDR·대상 주소가 준비된 홈서버 인벤토리.

## 처리와 연결

`../playbooks/verify-postgresql.yml`을 import한다.

## 확인할 조건

구축·재시작·설정 적용을 수행하지 않는다. 실제 동작 중인 클러스터와 포트 전달 경로가 필요하다.
