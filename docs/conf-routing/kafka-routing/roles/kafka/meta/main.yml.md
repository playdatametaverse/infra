# roles/kafka/meta/main.yml

Java 의존성의 파일별 라우팅 문서다.

- 대응 소스: `srcs/ansible/roles/kafka/meta/main.yml`
- [원본 파일](../../../../../../srcs/ansible/roles/kafka/meta/main.yml) · [전체 파일 지도](../../../../kafka-files.md)

## 역할

Kafka 역할의 의존성으로 `java` 역할을 선언한다.

## 입력·기본값

`dependencies`에 `role: java` 한 항목이 있다.

## 처리와 연결

Kafka 역할 실행 시 Java 역할이 먼저 처리된다. Java 역할은 패키지 작업을 `pkg` 역할에서 동적으로 불러온다.

## 확인할 조건

이 파일은 Kafka 서비스와 Java 프로세스를 실행하지 않는다. 의존성 선언과 실제 패키지 설치 성공은 별개다.

이 문서는 파일 내용을 기준으로 작성했다. 실제 설치·운영 성공 여부는 [검증 기록](../../../../kafka-validation.md)의 범위와 구분한다.

