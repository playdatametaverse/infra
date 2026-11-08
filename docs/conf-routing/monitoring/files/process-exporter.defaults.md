# process-exporter.defaults

소스: `srcs/monitoring/process-exporter.defaults`.

Ubuntu 패키지 서비스의 `/etc/default/prometheus-process-exporter`에 설치한다. YAML 설정 경로, 수신 0.0.0.0:9256, threads=false, children=false, gather-smaps=true를 ARGS에 전달한다. PSS 수집은 유지하며 스레드별 지표는 끈다. Windows LAN 전달 포트는 9261이다.
