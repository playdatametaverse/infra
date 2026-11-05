# home-server/inventory/group_vars/postgresql_stack.yml

홈서버 DB 환경값의 파일별 라우팅 문서다.

- 대응 소스: `srcs/ansible/home-server/inventory/group_vars/postgresql_stack.yml`
- [소스 파일](../../../../../../../../srcs/ansible/home-server/inventory/group_vars/postgresql_stack.yml) · [묶음 README](../../../../README.md)

## 역할

WSL 내부 수신 포트와 Windows LAN의 +5 광고 포트를 지정한다.

## 입력·기본값

DB5432/5437, Patroni8008/8013, etcd2379·2380/2384·2385, HAProxy5000·5001/5005·5006. 클러스터 이름 home-postgresql.

## 처리와 연결

광고 주소는 ansible_host를 사용하고 비밀번호는 별도 vault 변수에서 읽는다. 이 그룹 파일은 복제·클라이언트 CIDR을 빈 목록으로 제공한다. 홈서버의 복제 CIDR은 `inventory/host_vars/home-node-201.yml`, `home-node-202.yml`, `home-node-203.yml`의 관측값이 노드별로 덮어쓴다. 클라이언트 CIDR은 빈 목록을 유지한다.

## 확인할 조건

유효한 복제 CIDR과 비밀번호가 있어야 배포할 수 있다. 현재 세 노드는 Windows 5437 → WSL 5432의 실제 관측 출발지를 host_vars에 지정했다. WSL 네트워크나 전달 경로가 바뀌면 다시 관측해야 하며 이 파일이 Windows 전달 규칙을 만들지는 않는다.
