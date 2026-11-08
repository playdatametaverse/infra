# roles/java/defaults/main.yml

Java 역할 공통 입력의 파일별 라우팅 문서다.

- 대응 소스: `srcs/ansible/roles/java/defaults/main.yml`
- [소스 파일](../../../../../../../../srcs/ansible/roles/java/defaults/main.yml) · [묶음 README](../../../../README.md) · [파일 지도](../../../../../../../ansinle/kafka-files.md)

## 역할

Java 역할 공통 입력.

## 입력·기본값

java_major_version=21, 재정의 가능한 java_package·java_home, Ubuntu 아키텍처 이름 매핑.

## 처리와 연결

prepare.yml이 읽은 java_platform 값을 패키지·경로 기본값으로 사용한다.

## 확인할 조건

서비스는 명시 JAVA_HOME을 사용한다. 전역 java 명령의 버전만으로 판단하지 않는다.

이 문서는 현재 파일의 동작을 설명하며 실제 서버 배포·장애 시험의 완료를 뜻하지 않는다.
