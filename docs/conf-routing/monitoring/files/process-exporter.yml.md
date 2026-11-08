# process-exporter.yml

소스: `srcs/monitoring/process-exporter.yml`.

199~206 WSL의 `/etc/prometheus/process-exporter.yml`. Kafka는 java와 kafka.Kafka 클래스, PostgreSQL은 comm=postgres로 묶는다. Kafka Connect·Patroni·etcd·HAProxy·Nginx·Redis·ASGI·campus_jobs·앱 실행기·Prometheus·Grafana와 플러그인·알림 중계·exporter·Cloudflared·Tailscale은 각각 별도 그룹이다. 정적 그룹 이름과 첫 매칭 규칙을 사용하며 children=false와 함께 자식 중복 집계를 막는다. 광고·포인트 미배포 앱의 임의 프로세스 이름은 넣지 않았다.
