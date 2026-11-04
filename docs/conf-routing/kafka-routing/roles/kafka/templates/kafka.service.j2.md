# roles/kafka/templates/kafka.service.j2

Kafka systemd unit의 파일별 라우팅 문서다.

- 대응 소스: `srcs/ansible/roles/kafka/templates/kafka.service.j2`
- [원본 파일](../../../../../../srcs/ansible/roles/kafka/templates/kafka.service.j2) · [전체 파일 지도](../../../../kafka-files.md)

## 역할

Kafka를 서비스 사용자로 실행하고 실패 시 재시작하도록 설정한다.

## 입력·기본값

Kafka 사용자·홈·설정·로그 경로, Java 홈, 계산된 heap MB를 사용한다.

## 처리와 연결

`/etc/systemd/system/kafka.service`에 배포한다. network-online 이후 kafka-server-start.sh로 서버 설정을 읽는다. `Restart=on-failure`, `RestartSec=5`, `LimitNOFILE=100000`, `TimeoutStopSec=120`이다.

## 확인할 조건

서비스 자동 재시작은 클러스터 수준의 무중단 복구 검증이 아니다. systemd가 동작하는 Linux/WSL 환경이 필요하다.

이 문서는 파일 내용을 기준으로 작성했다. 실제 설치·운영 성공 여부는 [검증 기록](../../../../kafka-validation.md)의 범위와 구분한다.

