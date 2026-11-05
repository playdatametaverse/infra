# roles/kafka/tasks/service.yml

최초 기동과 외부 전달 포트 대기의 파일별 라우팅 문서다.

- 대응 소스: `srcs/ansible/roles/kafka/tasks/service.yml`
- [소스 파일](../../../../../../../../srcs/ansible/roles/kafka/tasks/service.yml) · [묶음 README](../../../../README.md) · [파일 지도](../../../../../../../ansinle/kafka-files.md)

## 역할

최초 기동과 외부 전달 포트 대기.

## 입력·기본값

Kafka 서비스명, 브로커·컨트롤러 광고 주소·포트, 시작 제한시간.

## 처리와 연결

systemd enabled/started 처리 후 wait.yml을 호출해 외부 브로커·컨트롤러 포트 응답을 기다린다.

## 확인할 조건

새 3노드는 함께 시작해 quorum을 형성한다. 순차 재시작 후에는 apply.yml이 wait.yml만 호출하므로 서비스 started와 daemon_reload를 반복하지 않는다.

이 문서는 현재 파일의 동작을 설명하며 실제 서버 배포·장애 시험의 완료를 뜻하지 않는다.
