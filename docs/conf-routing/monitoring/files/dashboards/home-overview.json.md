# home-overview.json

소스: `srcs/monitoring/dashboards/home-overview.json`.

Grafana Import용, UID metaverse-home-overview. 기존 8대 요약을 유지하고 201~203 카드 링크를 metaverse-node-services로 연결한다. 199·200·204·205·206 카드는 metaverse-host-detail로 연결하며 선택 노드와 최근 30분의 실시간 조회 범위를 전달한다. 사용률 40/60 임계값, 10초 갱신. 데이터 소스 UID는 현재 206의 fg3no3gqc5on4e이다.

201~203의 화면 표시 이름은 Kafka·PostgreSQL · 201/202/203이다. 내부 node 라벨(home-201~203), 주소, 쿼리 및 링크 식별자는 유지한다.
