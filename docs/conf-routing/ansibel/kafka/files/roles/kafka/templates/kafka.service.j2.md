# roles/kafka/templates/kafka.service.j2

Kafka systemd 서비스 템플릿의 파일별 라우팅 문서다.

- 대응 소스: `srcs/ansible/roles/kafka/templates/kafka.service.j2`
- [소스 파일](../../../../../../../../srcs/ansible/roles/kafka/templates/kafka.service.j2) · [묶음 README](../../../../README.md) · [파일 지도](../../../../../../../ansinle/kafka-files.md)

## 역할

Kafka systemd 서비스 템플릿.

## 입력·기본값

Kafka 사용자, JAVA_HOME, 명시 heap MB, 로그·설정 경로.

## 처리와 연결

Kafka 실행 명령과 실패 시 재시작, 종료 대기·파일 수 제한을 선언한다.

## 확인할 조건

Linux systemd 서비스이며 Windows 포트 프록시나 WSL 부팅 자동화를 설정하지 않는다.

이 문서는 현재 파일의 동작을 설명하며 실제 서버 배포·장애 시험의 완료를 뜻하지 않는다.
