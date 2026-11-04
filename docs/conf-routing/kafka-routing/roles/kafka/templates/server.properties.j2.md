# roles/kafka/templates/server.properties.j2

Kafka 서버 설정 템플릿의 파일별 라우팅 문서다.

- 대응 소스: `srcs/ansible/roles/kafka/templates/server.properties.j2`
- [원본 파일](../../../../../../srcs/ansible/roles/kafka/templates/server.properties.j2) · [전체 파일 지도](../../../../kafka-files.md)

## 역할

KRaft combined broker·controller 설정을 생성한다.

## 입력·기본값

`kafka_node_id`, `groups['kafka']`, 각 호스트 `ip`, broker/controller 포트, 데이터 경로를 사용한다.

## 처리와 연결

`tasks/main.yml`이 `/etc/kafka/server.properties` 기본 경로에 배포한다. voter ID는 각 호스트 이름 끝 숫자다. `listeners`와 `advertised.listeners`에 같은 ip를 사용한다. 기본 파티션 3, 복제 수 3, 최소 ISR 2, 내부 토픽 복제 수 3, 트랜잭션 최소 ISR 2, 토픽 자동 생성 false다.

## 확인할 조건

PLAINTEXT만 설정돼 있다. WSL NAT의 수신·광고 주소 분리, TLS·SASL·ACL, 동적 controller membership 변경 기능은 이 템플릿에 없다.

이 문서는 파일 내용을 기준으로 작성했다. 실제 설치·운영 성공 여부는 [검증 기록](../../../../kafka-validation.md)의 범위와 구분한다.

