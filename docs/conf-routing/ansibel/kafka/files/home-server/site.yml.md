# home-server/site.yml

홈서버 통합 실행의 파일별 라우팅 문서다.

- 대응 소스: `srcs/ansible/home-server/site.yml`
- [소스 파일](../../../../../../srcs/ansible/home-server/site.yml) · [묶음 README](../../README.md)

## 역할

서비스별 구축 파일을 순서대로 연결한다.

## 입력·기본값

같은 홈서버 인벤토리와 Kafka·PostgreSQL 필수 변수.

## 처리와 연결

`kafka.yml` 다음 `postgresql.yml`을 import한다. 각 파일은 독립 실행도 가능하다.

## 확인할 조건

site는 Kafka만 실행하는 파일이 아니다. PostgreSQL 비밀번호·복제 CIDR도 준비해야 한다.
