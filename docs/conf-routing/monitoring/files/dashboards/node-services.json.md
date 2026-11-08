# node-services.json

소스: `srcs/monitoring/dashboards/node-services.json`.

Grafana Import용, UID metaverse-node-services. node 변수는 home-201~203. 노드 전체 자원과 Kafka·PostgreSQL 두 카드를 표시하고 각 카드에서 metaverse-process-detail에 node·service를 전달한다. CPU 1분 평균/전체 CPU, PSS/전체 RAM, PSS 용량, 프로세스 실행 여부를 표시한다. 수집 중단은 별도 상태이며 애플리케이션 정상 여부를 보증하지 않는다.

201~203의 화면 표시 이름은 Kafka·PostgreSQL · 201/202/203이다. 내부 node 라벨(home-201~203), 주소, 쿼리 및 링크 식별자는 유지한다.
