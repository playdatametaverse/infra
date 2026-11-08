# Discord 알림

206 WSL의 Grafana가 10초마다 규칙을 평가하고 `127.0.0.1:9188/grafana`로 전달한다. Python 표준 라이브러리 중계가 Discord 전송과 장애별 중복 방지를 담당한다. 새 외부 수신 포트는 열지 않는다.

| 규칙 | 조건 | 알림 |
| --- | --- | --- |
| CPU / 메모리 / 루트 디스크 | 60% 이상 1분 지속 | 최초 및 10분 간격, 해제 시 복구 |
| 홈서버 지표 수집 | node 또는 home-process의 up=0이 1분 지속 | 장애당 최초 한 번, 복구 한 번 |
| AWS 지표 수집 | up=0이 5분 지속 | 장애당 최초 한 번, 복구 한 번. 현재 일시정지 |

CPU는 1분 rate를 전체 CPU 수에 맞춰 평균낸 사용률이다. WSL/Linux 지표이며 Windows 전체 사용량이 아니다. 네트워크 사용량은 퍼센트 임계값 알림 대상이 아니다. 실행 중 Grafana 규칙의 오류/데이터 없음 처리는 `grafana-alerting.json`에 명시한다. 전체 availability 쿼리가 비면 Alerting으로 처리하지만 개별 시계열 삭제 감지는 별도 구현하지 않았다. MissingSeries/Paused 해제는 복구 메시지로 보내지 않는다.

현재 AWS scrape 대상이 없으므로 `metaverse-aws-unreachable`은 `isPaused: true`다. AWS 수집 후 environment=aws, 노드마다 고유한 node 라벨, 실제 job 이름을 맞추고 PromQL 결과를 확인한 다음 활성화한다. 자원 규칙은 node 또는 aws-node job을 사용한다. 운영 시간 제한·배스천 장애 묶음·206 자체 외부 감시는 포함하지 않는다.

## 파일과 배포 위치

| 파일 | 위치 |
| --- | --- |
| relay.py | /opt/metaverse-alerts/relay.py |
| test_relay.py | /opt/metaverse-alerts/test_relay.py — 네트워크를 사용하지 않는 단위 검사 |
| metaverse-alert-relay.service | /etc/systemd/system/metaverse-alert-relay.service |
| grafana-alerting.json | /etc/grafana/provisioning/alerting/metaverse-alerts.json |

JSON의 `REPLACE_LOCAL_RELAY_TOKEN`을 206의 무작위 로컬 토큰으로 치환해 배포한다. 토큰은 `/etc/metaverse-alerts/relay-token`(root 0600)에 있으며 Git에는 넣지 않는다. Grafana 배포 JSON은 root:grafana 0640이다. 이 JSON은 알림 정책 트리를 관리하므로 다른 기존 정책이 있는 곳에 그대로 덮어쓰면 안 된다. 이번 적용 전에는 규칙 0개와 빈 수신점만 있는 것을 확인하고 기존 정책을 `/etc/metaverse-alerts/before-*.json`에 백업했다.

중계는 DynamicUser와 StateDirectory를 사용한다. `/var/lib/metaverse-alert-relay/incidents.sqlite3`에 성공한 전송 상태를 보관하므로 재시작해도 끊김 반복 메시지를 억제한다. 정상 종료된 장애의 키는 30일 보존한다. 전송 실패는 HTTP 503으로 반환해 Grafana가 재시도하게 하고, 성공한 것으로 기록하지 않는다. Discord가 수신한 직후 프로세스가 죽거나 응답이 유실되는 경우까지 네트워크상 정확히 한 번을 보장하지는 않는다.

## 웹훅 입력 — 206 WSL에서 직접

Discord 채널의 웹훅 URL은 비밀값이다. 다음 명령은 입력을 화면에 표시하지 않고 root 전용 파일에 저장한다. 저장소·대화에 URL을 기록하지 않는다.

```bash
sudo -v
read -rsp 'Discord webhook URL: ' discord_webhook; echo
printf '%s\n' "$discord_webhook" | sudo tee /etc/metaverse-alerts/discord-webhook >/dev/null
unset discord_webhook
sudo systemctl restart metaverse-alert-relay
```

systemd LoadCredential로 시작할 때 읽으므로 주소 변경 뒤 중계 서비스를 재시작한다. 빈 주소로는 Discord 전송을 하지 않고 503을 반환한다. 서버 상태만 확인하는 `/health`의 200 응답은 Discord 연결 성공을 의미하지 않는다.

## 확인

```bash
cd /opt/metaverse-alerts
python3 -m unittest -v test_relay
systemctl is-active metaverse-alert-relay grafana-server prometheus
curl -fsS http://127.0.0.1:9188/health
```

Grafana 규칙/접점은 파일 프로비저닝으로 관리한다. 변경 뒤 Grafana 재시작 또는 관리자 provisioning reload가 필요하다. 수집은 Prometheus가 담당하므로 Grafana 재시작과 별개다.

2026-11-08: 홈서버 규칙 4개와 일시정지된 AWS 규칙 1개 생성, 각 홈서버 쿼리 8개 시계열 반환을 확인했다. 웹훅 입력 후 장애·복구 실제 전송과 중복 억제를 확인했다. 지정 routing-doc-sync 스킬과 분석기는 PC에서 찾지 못했으며 Python AST 검사·단위 검사·수동 문서 대조를 사용했다. 지정 분석기 검증은 미완료다.

## 서비스별 사용량 문맥

199~206의 자원 경고를 실제 전송할 때만 `relay.py`의 `process_context`가 206의 로컬 Prometheus를 조회한다. 한 번의 PromQL 조회로 CPU·PSS·프로세스 개수와 두 exporter의 up을 가져오며 제한 시간은 3초다. 중복 알림·복구·연결 끊김에는 이 조회를 수행하지 않는다.

CPU는 최근 1분 사용 코어 수 / 해당 WSL 전체 CPU 수, 메모리는 PSS / 해당 WSL 전체 RAM이다. 프로세스가 실행 중인 등록 그룹만 표시하며 CPU·메모리 비율 중 큰 값 순으로 최대 8개를 표시한다. 이것은 관측한 서비스 비교이며 장애 원인을 확정하는 분석이 아니다. 디스크 초과의 원인 프로세스도 식별하지 않는다. 조회 시점의 값이므로 최초 임계값 초과 시점과 다를 수 있다.

node 또는 home-process 수집이 실패하면 이전 서비스 값을 표시하지 않는다. CPU rate에 필요한 표본이 없거나 값이 NaN이면 `미수집`으로 표시한다. Prometheus 조회가 실패해도 기본 경고 전송은 계속한다. 서비스별 값에는 별도 60% 경고 규칙을 추가하지 않는다.

204·205의 앱은 배포 전이므로 해당 안내를 표시한다. 앱 배포 시 `process-exporter.yml`의 실행 명령 매칭과 이 안내를 함께 갱신해야 한다. Windows 및 다른 WSL/Docker Desktop VM의 프로세스는 수집하지 않는다. 200에서 확인한 Docker Desktop MySQL 컨테이너도 이 범위 밖이다.
