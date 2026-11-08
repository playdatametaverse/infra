# roles/patroni/tasks/validate.yml

Patroni 입력 검사의 파일별 라우팅 문서다.

- 대응 소스: `srcs/ansible/roles/patroni/tasks/validate.yml`
- [소스 파일](../../../../../../../../srcs/ansible/roles/patroni/tasks/validate.yml) · [묶음 README](../../../../README.md)

## 역할

원격 연결 전에 클러스터·복제·인증·주소 입력을 검사한다.

## 입력·기본값

PostgreSQL/etcd 각3대 전체, quorum, 동기 노드1~2, boolean strict, TTL20 이상·loop1 이상·retry3 이상과 합산 제약, 비밀번호, 이름·CIDR·포트·메모리·수신 주소·설정 경로.

## 처리와 연결

비어 있거나 같은 두 비밀번호, 일부 대상 누락, 미지정/루프백 광고 주소, 잘못된 포트·CIDR과 0.0.0.0/0을 거부한다. max_connections는25 이상, 메모리는 양수와 kB·MB·GB 단위를 요구한다. PostgreSQL 수신 주소는 IPv4이며 설정 디렉터리와 고정 파일명의 관계도 대조한다.

## 확인할 조건

허용 CIDR을 자동 추정하지 않는다. 실제 IP와 네트워크 도달성은 별도 확인 대상이다.

## 현재 홈서버 반영 (2026-11-08)

추가 HBA는 개행 없는 local/host/hostssl/hostnossl 규칙인지 검사한다. 슬롯 동기화 변수 형식, 양의 정수 주기, PostgreSQL 17 이상, sync_replication_slots 활성화와 허용 슬롯 이름을 검사한다.
