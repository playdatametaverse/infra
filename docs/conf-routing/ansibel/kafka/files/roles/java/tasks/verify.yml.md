# roles/java/tasks/verify.yml

정확한 Java 실행 파일과 버전 검증의 파일별 라우팅 문서다.

- 대응 소스: `srcs/ansible/roles/java/tasks/verify.yml`
- [소스 파일](../../../../../../../../srcs/ansible/roles/java/tasks/verify.yml) · [묶음 README](../../../../README.md) · [파일 지도](../../../../../../../ansinle/kafka-files.md)

## 역할

정확한 Java 실행 파일과 버전 검증.

## 입력·기본값

java_home/bin/java, java_major_version.

## 처리와 연결

prepare.yml로 입력을 준비하고 verify-runtime.yml에 파일 존재·실행 권한·주 버전 검사를 위임한다.

## 확인할 조건

tasks_from: verify로 독립 실행 가능하다. 설치 없이 버전 불일치를 실패로 처리한다.

이 문서는 현재 파일의 동작을 설명하며 실제 서버 배포·장애 시험의 완료를 뜻하지 않는다.
