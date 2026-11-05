# roles/kafka/tasks/prepare.yml

Kafka 공통 변수와 실행 환경 준비의 파일별 라우팅 문서다.

- 대응 소스: `srcs/ansible/roles/kafka/tasks/prepare.yml`
- [소스 파일](../../../../../../../../srcs/ansible/roles/kafka/tasks/prepare.yml) · [묶음 README](../../../../README.md) · [파일 지도](../../../../../../../ansinle/kafka-files.md)

## 역할

Kafka 공통 변수와 실행 환경 준비.

## 입력·기본값

노드 변수, Ubuntu 24.04·systemd·메모리 팩트, java_home.

## 처리와 연결

validate.yml로 입력을 검사한 뒤 prepare-runtime.yml에 OS·heap 확인과 CLI 환경·접속 주소·예상 voter 목록 생성을 위임한다.

## 확인할 조건

독립 prepare 호출은 입력 검사를 포함한다. 상위 실행 파일에서 입력 검사를 마친 경우에만 내부 prepare-runtime.yml을 직접 연결한다. 역할 내부에 운영 IP를 넣지 않고 서비스 그룹과 명시 ID를 읽는다.

이 문서는 현재 파일의 동작을 설명하며 실제 서버 배포·장애 시험의 완료를 뜻하지 않는다.
