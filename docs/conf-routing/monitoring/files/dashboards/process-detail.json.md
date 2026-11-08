# process-detail.json

소스: `srcs/monitoring/dashboards/process-detail.json`.

Grafana Import용, UID metaverse-process-detail. node는 home-201~203, service는 kafka 또는 postgresql. CPU·메모리 비율, PSS 용량, 프로세스 개수와 CPU·PSS 추이 두 그래프를 표시한다. 10초 갱신, CPU 1분 평균. node 라벨로 기존 node job의 CPU 수와 RAM을 연결한다. Kafka 업무 지표·DB 업무 지표·디스크 I/O는 포함하지 않는다.

201~203의 화면 표시 이름은 Kafka·PostgreSQL · 201/202/203이다. 내부 node 라벨(home-201~203), 주소, 쿼리 및 링크 식별자는 유지한다.
