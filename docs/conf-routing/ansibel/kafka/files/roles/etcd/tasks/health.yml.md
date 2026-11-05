# roles/etcd/tasks/health.yml

etcd 실제 3멤버 상태 조회의 파일별 라우팅 문서다.

- 대응 소스: `srcs/ansible/roles/etcd/tasks/health.yml`
- [소스 파일](../../../../../../../../srcs/ansible/roles/etcd/tasks/health.yml) · [묶음 README](../../../../README.md) · [파일 지도](../../../../../../../ansinle/kafka-files.md)

## 역할

etcd 실제 3멤버 상태 조회.

## 입력·기본값

prepare가 만든 조회용 `etcd_query_endpoints`, 자기 조회 URL `etcd_local_client_url`, 광고 멤버 목록, 선택적 기존 완료 기록.

## 처리와 연결

조회용 목록으로 endpoint status·health·member list를 읽고 응답의 endpoint가 실제 조회한 주소와 같은지 확인한다. 자기 노드는 로컬 URL로, 다른 두 노드는 광고 URL로 조회하므로 세 노드 실행에서 외부 연결 6방향도 계속 검사한다.

동일 cluster ID, 고유 member ID, 실제 멤버 중 단일 leader, 버전, 멤버 이름·오류·learner 상태를 대조한다. 실제 membership의 peer/client URL은 조회용 로컬 URL이 아니라 기존 광고 URL과 비교한다. 자기 상태는 `etcd_local_client_url`로 선택해 보존된 cluster/member ID와 대조한다.

## 확인할 조건

보존된 cluster/member ID가 있으면 실제 ID와 일치해야 한다. 데이터 키·구성 기록을 쓰지 않는다.

이 문서는 현재 구현을 설명하며 실제 서버 배포 완료를 뜻하지 않는다.
