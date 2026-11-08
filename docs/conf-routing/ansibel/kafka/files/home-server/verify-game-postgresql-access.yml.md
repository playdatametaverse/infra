# home-server/verify-game-postgresql-access.yml

게임 서버 DB 접속 검사의 파일별 라우팅 문서다.

- 대응 소스: `srcs/ansible/home-server/verify-game-postgresql-access.yml`
- [소스 파일](../../../../../../srcs/ansible/home-server/verify-game-postgresql-access.yml) · [묶음 README](../../README.md)

## 역할

game_servers에서 HAProxy 읽기·쓰기 포트까지 TCP 연결을 검사한다.

## 입력·기본값

game_servers의 SSH 계정, haproxy 그룹의 광고 주소와 advertised_rw_port·advertised_ro_port.

## 처리와 연결

각 게임 서버에서 모든 HAProxy의 rw·ro 포트를 wait_for로 확인한다. 연결 시간 5초, 전체 대기 15초다.

## 확인할 조건

게임 앱·패키지·DB 데이터를 변경하지 않는다. SQL 비밀번호 인증·앱 쿼리·Cloudflare 경로 검사도 아니다.

## 현재 홈서버 반영 (2026-11-08)

현재 홈서버 HAProxy는 loopback 전용이다. 검사 시작 시 이 구성을 감지해 게임 서버용 프록시나 별도 경로가 필요하다는 오류로 중단한다. 게임 서버의 localhost를 잘못 검사하지 않는다.
