# prometheus-process-job.yml

소스: `srcs/monitoring/prometheus-process-job.yml`.

206의 기존 Prometheus scrape_configs에 병합하는 단일 job이다. 전체 설정 파일이 아니다. home-process는 199·200의 TCP 9256, 201~205의 TCP 9261, 206의 127.0.0.1:9256을 10초 간격·5초 제한으로 조회한다. environment·node·host_ip 라벨로 node_exporter와 연결한다. 기존 node job과 instance 포트는 다르므로 PromQL은 node 라벨을 이용한다. 연결 확인 후 기존 같은 이름 job을 교체하며 중복 추가하지 않는다.
