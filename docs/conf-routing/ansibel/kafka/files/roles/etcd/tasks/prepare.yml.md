# roles/etcd/tasks/prepare.yml

etcd 실행 환경·주소 목록 준비의 파일별 라우팅 문서다.

- 대응 소스: `srcs/ansible/roles/etcd/tasks/prepare.yml`
- [소스 파일](../../../../../../../../srcs/ansible/roles/etcd/tasks/prepare.yml) · [묶음 README](../../../../README.md) · [파일 지도](../../../../../../../ansinle/kafka-files.md)

## 역할

etcd 실행 환경·주소 목록 준비.

## 입력·기본값

validate를 통과한 변수와 Ubuntu 24.04 amd64·systemd 팩트.

## 처리와 연결

노드별 이름·데이터 경로·수신 주소·클라이언트 포트·광고 주소·포트를 먼저 fact로 보존하여 다른 역할도 hostvars에서 정확히 참조한다. 인벤토리에서 광고용 etcd_client_endpoints·etcd_peer_members·etcd_initial_cluster_entries·etcd_expected_manifest를 만든다.

`etcd_local_host`는 전체 수신인 0.0.0.0이면127.0.0.1, 특정 수신 주소이면 그 주소다. 실제 `etcd_client_port`로 `etcd_local_client_url`을 만들고, 조회용 `etcd_query_endpoints`에는 자기 인벤토리 호스트만 로컬 URL, 다른 멤버는 광고 URL을 넣는다. 광고용 목록과 기존 manifest에는 이 조회용 주소를 넣지 않는다.

## 확인할 조건

멤버 이름과 광고 URL 중복을 거부한다. 수신 포트와 광고 포트는 별도이며 AWS에서도 실제 수신 포트 변수를 사용한다. 모든 멤버의 expected_manifest를 대조해 버전·토큰·멤버 목록이 서로 다른 경우 중단한다. 노드별 조회 주소가 달라도 광고 멤버 정보와 기존 기록의 비교 기준은 바뀌지 않는다.

이 문서는 현재 구현을 설명하며 실제 서버 배포 완료를 뜻하지 않는다.
