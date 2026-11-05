# home-server/inventory/hosts.yml

홈서버 서비스 배치의 파일별 라우팅 문서다.

- 대응 소스: `srcs/ansible/home-server/inventory/hosts.yml`
- [소스 파일](../../../../../../../srcs/ansible/home-server/inventory/hosts.yml) · [묶음 README](../../../README.md)

## 역할

주소를 공통 역할과 분리하고 서비스별 그룹에 노드를 배정한다.

## 입력·기본값

kafka의 home-node-201·202·203, game_servers의 movement·service, postgresql_stack 하위의 postgresql·etcd·haproxy.

## 처리와 연결

192.168.0.201·202·203에 Kafka와 DB 구성을 함께 배정하고, 게임 서버는 .199·.200으로 지정한다. Kafka node.id는 1·2·3의 명시 값이다. 같은 inventory의 `host_vars/home-node-201.yml`·`home-node-202.yml`·`home-node-203.yml`은 해당 호스트 이름에 맞춰 관측한 PostgreSQL 복제 허용 출발지를 제공한다.

## 확인할 조건

동일 장비 배치는 환경 선택이다. PostgreSQL·etcd·HAProxy를 다른 호스트에 배정할 수 있으며 IP나 노드 ID 변경이 기존 데이터 이전을 수행하지 않는다.
