# roles/kafka/tasks/configure.yml

Kafka 설정·서비스 생성과 적용 필요 상태 보존의 파일별 라우팅 문서다.

- 대응 소스: `srcs/ansible/roles/kafka/tasks/configure.yml`
- [소스 파일](../../../../../../../../srcs/ansible/roles/kafka/tasks/configure.yml) · [묶음 README](../../../../README.md) · [파일 지도](../../../../../../../ansinle/kafka-files.md)

## 역할

Kafka 설정·서비스 생성과 적용 필요 상태 보존.

## 입력·기본값

서버·로그·systemd 템플릿, 기존 서비스 실행 여부.

## 처리와 연결

템플릿의 check-mode 미리보기 → 실행 중인 노드에 변경이 있으면 restart-required를 먼저 기록 → 실제 설정 파일 생성 → 남은 재시작 기록 확인.

## 확인할 조건

재시작은 apply.yml에서 수행한다. 설정 파일 변경만으로 실행 중 프로세스에 적용됐다고 판단하지 않는다.

이 문서는 현재 파일의 동작을 설명하며 실제 서버 배포·장애 시험의 완료를 뜻하지 않는다.
