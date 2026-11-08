# ports.json

소스: `srcs/monitoring/ports.json`.

공통 portproxy의 schemaVersion 1을 사용한다. `services`는 node-exporter(9105→9100), grafana(3000→3000), process-exporter(9261→9256), `nodes`는 201~206이다. 배포판은 Ubuntu-24.04이며 Windows LAN 주소를 정확히 지정한다. 201~205는 두 exporter, 206은 Grafana를 관리한다. 199·200은 미러링 직접 수집, 206 process-exporter는 loopback 수집이므로 여기에 없다. SSH·DB·Kafka 전달은 포함하지 않는다. 방화벽 생성은 이 JSON의 기능이 아니며 실행 안내의 별도 규칙을 적용한다.
