# roles/kafka/tasks/health.yml

컨트롤러 quorum과 메타데이터 복제 검증의 파일별 라우팅 문서다.

- 대응 소스: `srcs/ansible/roles/kafka/tasks/health.yml`
- [소스 파일](../../../../../../../../srcs/ansible/roles/kafka/tasks/health.yml) · [묶음 README](../../../../README.md) · [파일 지도](../../../../../../../ansinle/kafka-files.md)

## 역할

컨트롤러 quorum과 메타데이터 복제 검증.

## 입력·기본값

보존한 manifest, 컨트롤러 외부 주소, CLI 제한시간·재시도·응답 신선도.

## 처리와 연결

서비스·접속 → cluster/leader/voters ID와 광고 endpoint → kraft.version → voter Lag와 시각 검사. 현재 epoch 초를 읽어 밀리초로 변환하고 follower의 LastFetch·LastCaughtUp 시각과 비교한다.

## 확인할 조건

CLI 전체는 JSON이 아니며 CurrentVoters 값만 JSON으로 해석한다. 실제 세 노드 기동과 시간 동기화가 필요하다.

이 문서는 현재 파일의 동작을 설명하며 실제 서버 배포·장애 시험의 완료를 뜻하지 않는다.
