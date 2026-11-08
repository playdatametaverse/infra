# roles/kafka/meta/main.yml

Kafka 역할의 자동 의존성 선언의 파일별 라우팅 문서다.

- 대응 소스: `srcs/ansible/roles/kafka/meta/main.yml`
- [소스 파일](../../../../../../../../srcs/ansible/roles/kafka/meta/main.yml) · [묶음 README](../../../../README.md) · [파일 지도](../../../../../../../ansinle/kafka-files.md)

## 역할

Kafka 역할의 자동 의존성 선언.

## 입력·기본값

dependencies는 빈 목록이다.

## 처리와 연결

Java 설치 순서를 실행 파일에서 명시해 검증만 호출해도 Java 설치가 따라오지 않게 한다.

## 확인할 조건

일반 구축 진입점은 Java를 먼저 준비한다. 역할을 단독 조합할 때도 필요한 Java 환경을 마련해야 한다.

이 문서는 현재 파일의 동작을 설명하며 실제 서버 배포·장애 시험의 완료를 뜻하지 않는다.
