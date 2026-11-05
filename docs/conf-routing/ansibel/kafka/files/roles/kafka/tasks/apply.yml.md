# roles/kafka/tasks/apply.yml

한 노드씩 설정 변경 적용의 파일별 라우팅 문서다.

- 대응 소스: `srcs/ansible/roles/kafka/tasks/apply.yml`
- [소스 파일](../../../../../../../../srcs/ansible/roles/kafka/tasks/apply.yml) · [묶음 README](../../../../README.md) · [파일 지도](../../../../../../../ansinle/kafka-files.md)

## 역할

한 노드씩 설정 변경 적용.

## 입력·기본값

재시작 필요 상태, serial 1 실행, 건강 검사와 복제 상태.

## 처리와 연결

serial 1 검사 → 현재 quorum·복제 확인 → 변경 노드 재시작 → wait.yml의 포트 응답 대기 → quorum·파티션 복구 확인 → 정상 적용 후 restart-required 삭제. 재시작 뒤 service.yml의 기동 작업은 다시 호출하지 않는다.

## 확인할 조건

정상 상태를 확인하지 못하면 다음 노드 적용을 멈춘다. 전체 동시 재시작과 무중단 보장은 제공하지 않는다.

이 문서는 현재 파일의 동작을 설명하며 실제 서버 배포·장애 시험의 완료를 뜻하지 않는다.
