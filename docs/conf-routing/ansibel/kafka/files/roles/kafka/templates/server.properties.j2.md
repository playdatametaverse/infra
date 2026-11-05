# roles/kafka/templates/server.properties.j2

동적 KRaft 서버 설정 템플릿의 파일별 라우팅 문서다.

- 대응 소스: `srcs/ansible/roles/kafka/templates/server.properties.j2`
- [소스 파일](../../../../../../../../srcs/ansible/roles/kafka/templates/server.properties.j2) · [묶음 README](../../../../README.md) · [파일 지도](../../../../../../../ansinle/kafka-files.md)

## 역할

동적 KRaft 서버 설정 템플릿.

## 입력·기본값

명시 node.id, 수신 주소·9092/9093, 외부 광고 주소·9097/9098, controller bootstrap 목록, 저장 경로·복제 설정.

## 처리와 연결

BROKER·CONTROLLER combined 구성과 각각의 advertised.listeners를 생성한다. 정적 controller.quorum.voters는 생성하지 않는다.

## 확인할 조건

PLAINTEXT 구성이다. metadata.log.dir와 log.dirs는 동일 kafka_data_dir를 사용한다.

이 문서는 현재 파일의 동작을 설명하며 실제 서버 배포·장애 시험의 완료를 뜻하지 않는다.
