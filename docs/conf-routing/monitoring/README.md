# 모니터링 파일 라우팅

[실행 안내](../../../srcs/monitoring/README.md) · [통합 라우팅](../ROUTING-README.md)

소스 기준은 `srcs/monitoring/`, 대응 문서는 `docs/conf-routing/monitoring/files/`다. Windows 예약 작업, process-exporter 설정, Prometheus job과 Grafana 대시보드의 위치를 안내한다.

| 소스 | 대응 문서 |
| --- | --- |
| `README.md` | [README.md.md](files/README.md.md) |
| `ports.json` | [ports.json.md](files/ports.json.md) |
| `refresh-portproxy.ps1` | [refresh-portproxy.ps1.md](files/refresh-portproxy.ps1.md) |
| `register-portproxy-task.ps1` | [register-portproxy-task.ps1.md](files/register-portproxy-task.ps1.md) |
| `install-process-exporter.sh` | [install-process-exporter.sh.md](files/install-process-exporter.sh.md) |
| `process-exporter.yml` | [process-exporter.yml.md](files/process-exporter.yml.md) |
| `process-exporter.defaults` | [process-exporter.defaults.md](files/process-exporter.defaults.md) |
| `process-exporter.override.conf` | [process-exporter.override.conf.md](files/process-exporter.override.conf.md) |
| `prometheus-process-job.yml` | [prometheus-process-job.yml.md](files/prometheus-process-job.yml.md) |
| `dashboards/home-overview.json` | [home-overview.json.md](files/dashboards/home-overview.json.md) |
| `dashboards/node-services.json` | [node-services.json.md](files/dashboards/node-services.json.md) |
| `dashboards/process-detail.json` | [process-detail.json.md](files/dashboards/process-detail.json.md) |
| `dashboards/host-detail.json` | [host-detail.json.md](files/dashboards/host-detail.json.md) |
| `ip-helper/README.md` | [README.md.md](files/ip-helper/README.md.md) |
| `ip-helper/watch-iphelper.ps1` | [watch-iphelper.ps1.md](files/ip-helper/watch-iphelper.ps1.md) |
| `ip-helper/manage-iphelper-task.ps1` | [manage-iphelper-task.ps1.md](files/ip-helper/manage-iphelper-task.ps1.md) |
| `ip-helper/test-iphelper.ps1` | [test-iphelper.ps1.md](files/ip-helper/test-iphelper.ps1.md) |
| `alerts/test_relay.py` | [test_relay.py.md](files/alerts/test_relay.py.md) |
| `alerts/metaverse-alert-relay.service` | [metaverse-alert-relay.service.md](files/alerts/metaverse-alert-relay.service.md) |
| `alerts/grafana-alerting.json` | [grafana-alerting.json.md](files/alerts/grafana-alerting.json.md) |
| `alerts/README.md` | [README.md.md](files/alerts/README.md.md) |
| `alerts/relay.py` | [relay.py.md](files/alerts/relay.py.md) |

공통 규칙 처리 함수는 [기존 portproxy.ps1 라우팅](../set-up/windows-portproxy/files/portproxy.ps1.md)을 따른다. 해당 코드는 수정하지 않고 런타임에 복사한다. 지정 분석기 누락 및 실제 재부팅 미검증 범위는 실행 안내에 기록했다.
