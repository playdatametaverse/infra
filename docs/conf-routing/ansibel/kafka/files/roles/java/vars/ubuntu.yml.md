# roles/java/vars/ubuntu.yml

Ubuntu OpenJDK 패키지·경로의 파일별 라우팅 문서다.

- 대응 소스: `srcs/ansible/roles/java/vars/ubuntu.yml`
- [소스 파일](../../../../../../../../srcs/ansible/roles/java/vars/ubuntu.yml) · [묶음 README](../../../../README.md) · [파일 지도](../../../../../../../ansinle/kafka-files.md)

## 역할

Ubuntu OpenJDK 패키지·경로.

## 입력·기본값

openjdk-21-jre-headless, x86_64→amd64·aarch64→arm64 경로.

## 처리와 연결

prepare.yml에서 java_platform 이름 공간으로 읽는다.

## 확인할 조건

Ubuntu 24.04 지원 검사와 함께 사용한다. 별도 Corretto APT 저장소를 등록하지 않는다.

이 문서는 현재 파일의 동작을 설명하며 실제 서버 배포·장애 시험의 완료를 뜻하지 않는다.
