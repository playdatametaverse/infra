# home-server/verify-game-access.yml

게임 서버에서 브로커 TCP 접속 검사의 파일별 라우팅 문서다.

- 대응 소스: `srcs/ansible/home-server/verify-game-access.yml`
- [소스 파일](../../../../../../srcs/ansible/home-server/verify-game-access.yml) · [묶음 README](../../README.md) · [파일 지도](../../../../../ansinle/kafka-files.md)

## 역할

게임 서버에서 브로커 TCP 접속 검사.

## 입력·기본값

game_servers 그룹과 각 Kafka 광고 주소·포트.

## 처리와 연결

게임 서버에 SSH로 접속해 각 브로커 Windows 전달 포트에 wait_for를 실행한다.

## 확인할 조건

앱 설정·패키지를 변경하지 않는다. TCP 성공이 업무 메시지 처리·Cloudflare 경로 정상까지 증명하지는 않는다.

이 문서는 현재 파일의 동작을 설명하며 실제 서버 배포·장애 시험의 완료를 뜻하지 않는다.
