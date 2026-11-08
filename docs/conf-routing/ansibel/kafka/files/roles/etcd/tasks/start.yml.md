# roles/etcd/tasks/start.yml

etcd 서비스 시작과 내부 포트 대기의 파일별 라우팅 문서다.

- 대응 소스: `srcs/ansible/roles/etcd/tasks/start.yml`
- [소스 파일](../../../../../../../../srcs/ansible/roles/etcd/tasks/start.yml) · [묶음 README](../../../../README.md) · [파일 지도](../../../../../../../ansinle/kafka-files.md)

## 역할

etcd 서비스 시작과 내부 클라이언트 포트 대기.

## 입력·기본값

설정·unit·manifest가 준비된 전체 멤버, prepare의 `etcd_local_host`와 실제 `etcd_client_port`.

## 처리와 연결

서비스 enabled·started를 보장하고 각 노드의 내부 클라이언트 포트 응답을 기다린다. 홈서버 기본값은 127.0.0.1:2379, AWS 수신 포트 설정에서는 127.0.0.1:2384이며 특정 bind 주소가 있으면 그 주소를 사용한다.

## 확인할 조건

기존 서비스를 무조건 재시작하지 않는다. 자기 Windows 광고 주소를 통해 다시 들어오는 경로에 기동 확인을 의존하지 않는다. 다른 멤버의 외부 경로와 실제 클러스터 검사는 record·verify의 health가 담당한다.

이 문서는 현재 구현을 설명하며 실제 서버 배포 완료를 뜻하지 않는다.
