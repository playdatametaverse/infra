# roles/kafka/tasks/prepare-runtime.yml

검증된 Kafka 입력의 실행 변수 준비의 파일별 라우팅 문서다.

- 대응 소스: `srcs/ansible/roles/kafka/tasks/prepare-runtime.yml`
- [소스 파일](../../../../../../../../srcs/ansible/roles/kafka/tasks/prepare-runtime.yml) · [묶음 README](../../../../README.md) · [파일 지도](../../../../../../../ansinle/kafka-files.md)

## 역할

검증된 Kafka 입력의 실행 변수 준비.

## 입력·기본값

validate.yml을 통과한 노드·주소·경로·heap 입력, Ubuntu·systemd·메모리 팩트, 준비한 java_home.

## 처리와 연결

OS·heap 조건 확인 → CLI 환경 준비 → 서비스 그룹에서 브로커·컨트롤러 주소와 예상 voter 목록 생성.

## 확인할 조건

입력 검사를 완료한 prepare.yml 또는 상위 실행 파일에서 호출하는 내부 작업이다. validate를 생략하는 독립 진입점으로 사용하지 않는다.

이 문서는 현재 파일의 동작을 설명하며 실제 서버 배포·장애 시험의 완료를 뜻하지 않는다.
