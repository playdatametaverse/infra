# roles/java/tasks/prepare.yml

Java 독립 준비와 환경 검사의 파일별 라우팅 문서다.

- 대응 소스: `srcs/ansible/roles/java/tasks/prepare.yml`
- [소스 파일](../../../../../../../../srcs/ansible/roles/java/tasks/prepare.yml) · [묶음 README](../../../../README.md) · [파일 지도](../../../../../../../ansinle/kafka-files.md)

## 역할

Java 독립 준비와 환경 검사.

## 입력·기본값

Ubuntu 24.04 또는 Amazon Linux 2023, x86_64·aarch64, Java 주 버전과 경로.

## 처리와 연결

OS·아키텍처 검사 → 해당 vars 파일 로드 → 설치 입력 검사.

## 확인할 조건

패키지를 설치하지 않으며 verify에서도 동일하게 호출한다.

이 문서는 현재 파일의 동작을 설명하며 실제 서버 배포·장애 시험의 완료를 뜻하지 않는다.
