# roles/java/defaults/main.yml

Java 기본 경로의 파일별 라우팅 문서다.

- 대응 소스: `srcs/ansible/roles/java/defaults/main.yml`
- [원본 파일](../../../../../../srcs/ansible/roles/java/defaults/main.yml) · [전체 파일 지도](../../../../kafka-files.md)

## 역할

Kafka와 Java 설치 검사에서 사용할 Java 홈을 지정한다.

## 입력·기본값

`java_home: /usr/lib/jvm/java-17-amazon-corretto`가 기본값이다.

## 처리와 연결

Java 작업의 버전 검사, Kafka CLI 환경, Kafka systemd 환경에서 참조한다.

## 확인할 조건

패키지 이름은 OS별 vars 파일에서 정한다. 설치 위치를 바꾸면 실제 실행 파일 경로와 함께 대조해야 한다.

이 문서는 파일 내용을 기준으로 작성했다. 실제 설치·운영 성공 여부는 [검증 기록](../../../../kafka-validation.md)의 범위와 구분한다.

