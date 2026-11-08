# roles/kafka/tasks/main.yml

Kafka 구축 단계 연결의 파일별 라우팅 문서다.

- 대응 소스: `srcs/ansible/roles/kafka/tasks/main.yml`
- [소스 파일](../../../../../../../../srcs/ansible/roles/kafka/tasks/main.yml) · [묶음 README](../../../../README.md) · [파일 지도](../../../../../../../ansinle/kafka-files.md)

## 역할

Kafka 구축 단계 연결.

## 입력·기본값

prepare·inspect·provision 작업 파일과 Java 실행 경로.

## 처리와 연결

prepare.yml로 입력·환경을 준비하고 inspect.yml로 기존 데이터를 확인한 뒤 provision.yml을 호출한다. provision.yml은 설치·설정·초기 구성·기동을 수행한다.

## 확인할 조건

독립 main 호출은 입력 준비와 기존 데이터 검사를 포함한다. 순차 재시작과 전체 검증은 홈서버 실행 파일의 후속 play가 담당한다.

이 문서는 현재 파일의 동작을 설명하며 실제 서버 배포·장애 시험의 완료를 뜻하지 않는다.
