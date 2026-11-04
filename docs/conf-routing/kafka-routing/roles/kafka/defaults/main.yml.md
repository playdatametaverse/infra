# roles/kafka/defaults/main.yml

Kafka 기본 변수의 파일별 라우팅 문서다.

- 대응 소스: `srcs/ansible/roles/kafka/defaults/main.yml`
- [원본 파일](../../../../../../srcs/ansible/roles/kafka/defaults/main.yml) · [전체 파일 지도](../../../../kafka-files.md)

## 역할

Kafka 설치 출처·버전·경로·포트·heap·검증 토픽의 기본값을 제공한다.

## 입력·기본값

Kafka `4.3.1`, Scala `2.13`. 설치 경로 `/opt/kafka_2.13-4.3.1`, 링크 `/opt/kafka`, 설정 `/etc/kafka`, 데이터 `/var/lib/kafka/data`, 로그 `/var/log/kafka`. broker `9092`, controller `9093`. heap 비율 `0.25`, 최소 `256MB`, 최대 `6144MB`. 검증 토픽 `infra-check`.

## 처리와 연결

`tasks/main.yml`과 템플릿에서 사용한다. 다운로드는 dlcdn → downloads → archive 순서이며 `kafka_sha512`로 검증한다.

## 확인할 조건

버전 변경 시 URL·해시·Java 호환성을 함께 확인한다. 복제 수 3과 최소 ISR 2는 이 파일의 변수가 아니라 서버 템플릿에 고정돼 있다.

이 문서는 파일 내용을 기준으로 작성했다. 실제 설치·운영 성공 여부는 [검증 기록](../../../../kafka-validation.md)의 범위와 구분한다.

