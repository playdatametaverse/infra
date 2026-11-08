# grafana-alerting.json

소스: `srcs/monitoring/alerts/grafana-alerting.json`.

5개 Grafana 규칙, 로컬 webhook 접점, project=metaverse 정책을 정의한다. 10초 평가, 자원 60초·AWS 300초 대기, 정책 반복 10분이다. AWS 규칙은 일시정지다. 로컬 토큰 자리표시는 배포 때 치환한다. 정책 트리 전체를 관리하므로 기존 정책이 있으면 먼저 병합해야 한다.
