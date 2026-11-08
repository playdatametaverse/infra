# roles/java/tasks/verify-runtime.yml

준비된 Java 실행 파일의 내부 검증의 파일별 라우팅 문서다.

- 대응 소스: `srcs/ansible/roles/java/tasks/verify-runtime.yml`
- [소스 파일](../../../../../../../../srcs/ansible/roles/java/tasks/verify-runtime.yml) · [묶음 README](../../../../README.md) · [파일 지도](../../../../../../../ansinle/kafka-files.md)

## 역할

준비된 Java 실행 파일의 내부 검증.

## 입력·기본값

prepare.yml에서 준비한 java_home·java_major_version.

## 처리와 연결

정확한 java_home/bin/java의 존재·실행 가능 여부와 -version 결과를 검사한다.

## 확인할 조건

prepare 이후 호출하는 내부 작업이다. 독립 검증은 준비를 포함하는 verify.yml을 사용한다. 패키지는 설치하지 않는다.

이 문서는 현재 파일의 동작을 설명하며 실제 서버 배포·장애 시험의 완료를 뜻하지 않는다.
