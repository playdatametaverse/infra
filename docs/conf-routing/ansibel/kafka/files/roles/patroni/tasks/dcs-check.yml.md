# roles/patroni/tasks/dcs-check.yml

DCS 소유 관계 검사의 파일별 라우팅 문서다.

- 대응 소스: `srcs/ansible/roles/patroni/tasks/dcs-check.yml`
- [소스 파일](../../../../../../../../srcs/ansible/roles/patroni/tasks/dcs-check.yml) · [묶음 README](../../../../README.md)

## 역할

etcd의 Patroni 범위와 로컬 DB·manifest가 함께 존재하고 같은 DB 식별자를 가리키는지 확인한다.

## 입력·기본값

prepare의 `patroni_dcs_query_endpoint`, namespace/cluster, 전체 노드의 기존 DB/manifest 상태와 patroni_existing_system_id.

## 처리와 연결

같은 인벤토리 호스트에 etcd가 있으면 내부 주소·수신 포트, 없으면 준비된 첫 외부 endpoint의 etcd v3 range API로 해당 범위의 키를 조회한다. initialize 키의 base64 값을 해석하고 기존 로컬 system identifier가 하나로 일치하는지, 그 값이 DCS initialize와 같은지 대조한다. 기존 DCS만 있거나 기존 DB만 남은 구성, 식별자가 다른 저장소를 거부한다.

## 확인할 조건

조회는 한 번 수행한다. 기존 키를 삭제하거나 새 클러스터에 강제 편입하지 않는다.
