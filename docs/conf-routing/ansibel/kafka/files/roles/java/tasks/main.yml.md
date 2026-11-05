# roles/java/tasks/main.yml

Java 준비·설치·검증 연결의 파일별 라우팅 문서다.

- 대응 소스: `srcs/ansible/roles/java/tasks/main.yml`
- [소스 파일](../../../../../../../../srcs/ansible/roles/java/tasks/main.yml) · [묶음 README](../../../../README.md) · [파일 지도](../../../../../../../ansinle/kafka-files.md)

## 역할

Java 준비·설치·검증 연결.

## 입력·기본값

Java 기본 변수와 OS 팩트.

## 처리와 연결

prepare.yml을 always 태그로 호출한 뒤 install.yml로 설치·실행 파일 검증을 연결한다. install.yml은 준비를 반복하지 않는다.

## 확인할 조건

검증 진입점은 설치 작업을 생략한다. 패키지 관리자의 자체 스크립트 동작은 별개다.

이 문서는 현재 파일의 동작을 설명하며 실제 서버 배포·장애 시험의 완료를 뜻하지 않는다.
