# roles/java/vars/amazon.yml

기존 Amazon Linux 지원용 Java 변수의 파일별 라우팅 문서다.

- 대응 소스: `srcs/ansible/roles/java/vars/amazon.yml`
- [소스 파일](../../../../../../../../srcs/ansible/roles/java/vars/amazon.yml) · [묶음 README](../../../../README.md) · [파일 지도](../../../../../../../ansinle/kafka-files.md)

## 역할

기존 Amazon Linux 지원용 Java 변수.

## 입력·기본값

Corretto 21 패키지와 아키텍처가 포함된 JAVA_HOME.

## 처리와 연결

Java 역할의 OS별 변수로 읽는다.

## 확인할 조건

이 파일이 있다고 Kafka 홈서버 진입점이 Amazon Linux를 지원하는 것은 아니다.

이 문서는 현재 파일의 동작을 설명하며 실제 서버 배포·장애 시험의 완료를 뜻하지 않는다.
