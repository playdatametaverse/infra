# roles/kafka/tasks/provision.yml

준비와 상태 검사를 마친 Kafka 내부 구축의 파일별 라우팅 문서다.

- 대응 소스: `srcs/ansible/roles/kafka/tasks/provision.yml`
- [소스 파일](../../../../../../../../srcs/ansible/roles/kafka/tasks/provision.yml) · [묶음 README](../../../../README.md) · [파일 지도](../../../../../../../ansinle/kafka-files.md)

## 역할

준비와 상태 검사를 마친 Kafka 내부 구축.

## 입력·기본값

prepare 또는 prepare-runtime의 실행 변수와 inspect의 기존 데이터·초기 구성·서비스 상태 결과.

## 처리와 연결

install.yml → configure.yml → bootstrap.yml → service.yml을 순서대로 호출한다.

## 확인할 조건

main 또는 상위 실행 파일에서 입력·환경 준비와 inspect를 완료해야 한다. 데이터 검사 없이 설치만 실행하는 독립 기능이 아니다.

이 문서는 현재 파일의 동작을 설명하며 실제 서버 배포·장애 시험의 완료를 뜻하지 않는다.
