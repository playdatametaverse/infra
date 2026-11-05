# home-server/inventory/host_vars/home-node-203.yml

홈서버 203번의 PostgreSQL 허용 출발지에 대한 파일별 라우팅 문서다.

- 대응 소스: `srcs/ansible/home-server/inventory/host_vars/home-node-203.yml`
- [소스 파일](../../../../../../../../srcs/ansible/home-server/inventory/host_vars/home-node-203.yml) · [묶음 README](../../../../README.md)

## 역할

home-node-203에 들어오는 복제·관리 DB 연결의 허용 출발지를 지정한다.

## 입력·기본값

`postgresql_replication_cidrs: ["172.30.240.1/32"]`. 다른 두 노드에서 192.168.0.203:5437 → WSL 5432의 임시 TCP 수신으로 접속했을 때 관측한 출발지다.

## 처리와 연결

그룹의 빈 복제 CIDR 목록을 이 호스트에서만 덮어쓴다. Patroni 준비 작업이 복제 계정의 물리 복제 규칙과 관리 계정의 postgres DB 접속 규칙으로 반영한다. `postgresql_client_cidrs`는 이 파일에서 변경하지 않으며 그룹의 빈 목록을 유지한다.

## 확인할 조건

WSL 네트워크나 Windows 전달 경로가 바뀌면 출발지를 다시 관측한다. 이번 TCP 확인은 DB 설치·인증·복제·HAProxy 검증 완료를 뜻하지 않는다.
