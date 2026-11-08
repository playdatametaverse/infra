# roles/kafka/tasks/wait.yml

외부 브로커·컨트롤러 포트 응답 대기의 파일별 라우팅 문서다.

- 대응 소스: `srcs/ansible/roles/kafka/tasks/wait.yml`
- [소스 파일](../../../../../../../../srcs/ansible/roles/kafka/tasks/wait.yml) · [묶음 README](../../../../README.md) · [파일 지도](../../../../../../../ansinle/kafka-files.md)

## 역할

외부 브로커·컨트롤러 포트 응답 대기.

## 입력·기본값

광고 주소·포트와 kafka_start_timeout.

## 처리와 연결

브로커와 컨트롤러의 외부 접속 포트에 각각 wait_for를 실행한다. service.yml은 최초 기동 뒤, apply.yml은 순차 재시작 뒤에 호출한다.

## 확인할 조건

서비스 시작·활성화·daemon_reload를 수행하지 않는다. TCP 대기 이후의 quorum·복제 상태 검사는 health.yml 등 후속 작업에서 확인한다.

이 문서는 현재 파일의 동작을 설명하며 실제 서버 배포·장애 시험의 완료를 뜻하지 않는다.
