# roles/java/tasks/install.yml

준비된 Java 설정의 내부 설치 작업의 파일별 라우팅 문서다.

- 대응 소스: `srcs/ansible/roles/java/tasks/install.yml`
- [소스 파일](../../../../../../../../srcs/ansible/roles/java/tasks/install.yml) · [묶음 README](../../../../README.md) · [파일 지도](../../../../../../../ansinle/kafka-files.md)

## 역할

준비된 Java 설정의 내부 설치 작업.

## 입력·기본값

prepare.yml에서 준비한 java_package·java_home·java_major_version과 대상 OS 팩트.

## 처리와 연결

pkg 역할의 install 작업으로 필요한 패키지를 설치한 뒤 verify-runtime.yml로 실제 실행 파일을 검증한다.

## 확인할 조건

main 또는 상위 실행 파일이 prepare를 먼저 완료해야 한다. 독립 설치 전용 진입점이 아니며 준비·OS 변수 로드를 반복하지 않는다.

이 문서는 현재 파일의 동작을 설명하며 실제 서버 배포·장애 시험의 완료를 뜻하지 않는다.
