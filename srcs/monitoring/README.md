# 홈서버 모니터링

[파일별 라우팅](../../docs/conf-routing/monitoring/README.md)

## WSL IP 변경에 따른 포트프록시 갱신

Windows 작업 `Metaverse-Monitoring-PortProxy`가 1분마다 실행 중인 WSL의 IPv4를 확인한다. 부팅 45초 후와 WSL 소유 사용자 로그인 시에도 실행한다. 현재 IP와 같으면 변경하지 않는다. 지표 수집 주기 10초와 별개의 작업이다.

| 대상 Windows | 관리하는 TCP 전달 | 용도 |
| --- | --- | --- |
| 192.168.0.201~205 | 각 LAN 주소:9105 → 해당 WSL IP:9100 | node_exporter |
| 192.168.0.201~205 | 각 LAN 주소:9261 → 해당 WSL IP:9256 | process-exporter |
| 192.168.0.206 | LAN 주소:3000 → 해당 WSL IP:3000 | Grafana |

`.206`의 Prometheus는 자기 exporter를 `127.0.0.1:9100`으로 수집하므로 추가 외부 exporter 포트는 만들지 않는다. `.199/.200`은 LAN 9100으로 직접 수집하며 이 작업의 대상이 아니다.

기존 `../set-up/windows-portproxy/portproxy.ps1`을 런타임 폴더에 복사해 재사용한다. 모니터링 설정에 없는 SSH·Kafka·DB 전달 규칙과 방화벽은 변경하지 않는다. 따라서 이 작업이 SSH·DB 전달까지 자동 복구하는 것은 아니다. WSL이 중지되어 있으면 건너뛰고 다음 실행에서 재확인한다. WSL 시작·재시작이나 서비스 재시작은 하지 않는다.

## 등록과 상태 확인

대상 PC에서 WSL 소유 사용자의 **관리자 Windows PowerShell**로 실행한다. 해당 사용자의 `Ubuntu-24.04`가 실행 중이어야 등록 전 검사를 통과한다. 실행 예시:

```powershell
.\register-portproxy-task.ps1 -Node 201
Get-ScheduledTaskInfo -TaskName Metaverse-Monitoring-PortProxy
Get-Content C:\ProgramData\MetaverseMonitoring\last-run.json
```

저장소 전체가 없는 배포 폴더에서는 `refresh-portproxy.ps1`, `ports.json`, 공통 `portproxy.ps1`을 함께 복사하고 `-ProxyScript`에 공통 스크립트의 실제 경로를 전달한다.

런타임은 `C:\ProgramData\MetaverseMonitoring`에 설치한다. 폴더 접근은 Administrators·SYSTEM으로 제한하며 작업은 WSL 소유 사용자, S4U, 관리자 권한으로 실행한다. 비밀번호를 저장하지 않으며 로그온 세션이 없어도 실행할 수 있다. 네트워크 공유나 저장된 네트워크 자격증명을 사용하지 않는다. 중복 실행은 무시하며 최대 실행 시간은 3분이다.

`last-run.json`은 마지막 실행 한 건만 저장한다. `status`는 `ok`, `skipped-wsl-stopped`, `error`다. 작업 종료 코드 0만으로 WSL 서비스 실행을 판단하지 말고 status도 확인한다. 정상 시 전달 규칙 저장과 WSL TCP 연결을 검증한다. 오류 시 종료 코드 1을 반환하고 다음 주기에 재시도한다.

중지하려면 다음을 실행한다. 기존 전달 규칙은 유지된다.

```powershell
Disable-ScheduledTask -TaskName Metaverse-Monitoring-PortProxy
```

## 적용 확인 — 2026-11-08

- `.201~.206`에 등록하고 예약 작업의 종료 코드 0, 규칙 검증, WSL 서비스 TCP 연결을 확인했다. `.205`는 대화형 로그인 세션이 없는 상태에서도 성공했다.
- 기존 공통 포트프록시 모의 검사 41개와 새 PowerShell 파일의 구문 검사를 통과했다.
- `.206` Prometheus의 홈서버 8개 대상이 모두 UP이고 수집 간격은 10초다. Grafana `/api/health`는 HTTP 200이다.
- 실제 재부팅·WSL IP 변경에 의한 복구 시험은 운영 서비스 중단을 피하기 위해 수행하지 않았다. 부팅 트리거 등록과 실제 재부팅 검증은 구분한다.
- 지정된 `routing-doc-sync` / `sync-powershell.ps1` 분석기는 현재 PC에서 찾지 못했다. 네이티브 PowerShell 구문 검사와 수동 문서 대조를 사용했으며 지정 분석기 검증은 미완료다.

AWS 수집 연결은 이 예약 작업과 별도다.

## Kafka·PostgreSQL 자원 분리 — 2026-11-08

201·202·203의 WSL에 Ubuntu 패키지 `prometheus-process-exporter` 0.7.10-3ubuntu0.24.04.3을 설치했다. Kafka·PostgreSQL 서비스는 재시작하지 않았다. 서비스 전용 Kafka/JMX/PostgreSQL exporter는 이번 범위에 포함하지 않는다.

| 저장소 파일 | 설치 위치 / 사용법 |
| --- | --- |
| `process-exporter.yml` | 세 WSL의 `/etc/prometheus/process-exporter.yml` |
| `process-exporter.defaults` | `/etc/default/prometheus-process-exporter` |
| `process-exporter.override.conf` | `/etc/systemd/system/prometheus-process-exporter.service.d/override.conf` |
| `prometheus-process-job.yml` | 206의 `/etc/prometheus/prometheus.yml`의 `scrape_configs`에 항목으로 추가 |
| `ports.json` | 세 Windows의 `C:\ProgramData\MetaverseMonitoring\ports.json`에도 반영 |
| `dashboards/home-overview.json` | Grafana Import: 전체 8대, 201~203은 서비스 선택 화면으로 연결 |
| `dashboards/node-services.json` | Grafana Import: 선택한 노드의 Kafka·PostgreSQL 카드 |
| `dashboards/process-detail.json` | Grafana Import: 선택한 노드·서비스의 CPU·메모리 추이 |

초기 두 그룹 구성에서는 exporter가 `comm=java`이면서 실행 클래스가 `kafka.Kafka`인 브로커만 `kafka`로, `comm=postgres`인 모든 PostgreSQL 프로세스를 `postgresql`로 묶는다. Kafka Connect·Patroni·etcd는 두 그룹에 포함하지 않으며, 아래 확장 구성에서는 별도 그룹으로 수집한다. PID를 그룹 이름으로 사용하지 않으며 스레드별 수집과 자식 자동 포함을 끈다.

메모리는 `memtype="proportionalResident"`인 PSS를 사용한다. PostgreSQL 프로세스들의 RSS를 단순 합산하지 않는다. PSS 조회를 위해 사용자가 승인한 `CAP_SYS_PTRACE`와 `CAP_DAC_READ_SEARCH`만 prometheus 계정의 해당 서비스에 부여했다. 이 권한은 기술적으로 다른 프로세스의 정보 접근 범위가 넓으므로 일반 서비스 전체에 부여하면 안 된다. 서비스 파일에만 제한하고 쓰기 방지·새 권한 획득 방지 설정을 둔다.

CPU 사용률은 최근 1분 CPU 시간 증가량을 해당 WSL의 전체 논리 CPU 수로 나눈 비율이다. 메모리 비율은 서비스 PSS / 해당 WSL 전체 RAM이다. 프로세스 실행 여부는 DB 쿼리나 Kafka 통신이 정상이라는 뜻이 아니다. 전체 서버 값에는 별도 서비스·커널 메모리도 있어 두 그룹의 합과 일치하지 않는다.

### 통신과 재적용

206 Prometheus → `192.168.0.201~203:9261` → Windows portproxy → 각 WSL `9256/metrics`. `home-process` job은 10초 수집, 5초 제한이다. 기존 8대 `node` job은 유지한다.

Windows 방화벽에는 `Metaverse-ProcessExporter-206` 허용 규칙과 `Metaverse-ProcessExporter-BlockOther` 차단 규칙을 추가했다. TCP 9261의 출발지 `192.168.0.206`만 허용하며, 다른 IPv4 출발지는 명시적으로 차단해 기존 넓은 허용 규칙으로도 접근하지 못하게 한다. WSL에서 직접 loopback으로 확인하는 것은 가능하다. 기존 예약 작업이 1분마다 새 전달 경로도 갱신한다. `register-portproxy-task.ps1` 자체는 방화벽을 생성하지 않는다.

설정 파일 재적용 후 WSL에서 exporter만 다시 읽힌다:

```bash
sudo systemctl daemon-reload
sudo systemctl enable prometheus-process-exporter
sudo systemctl restart prometheus-process-exporter
curl -fsS http://127.0.0.1:9256/metrics
```

Prometheus는 기존 설정을 백업하고 새 job을 병합한 뒤 `promtool check config /etc/prometheus/prometheus.yml`을 통과하면 `sudo systemctl kill --kill-who=main --signal=HUP prometheus`로 갱신한다. job 파일 단독으로 전체 설정을 덮어쓰면 안 된다. 이번 백업은 `/etc/prometheus/prometheus.yml.before-process-20261108T173548`이다. exporter 설정과 Windows ports.json도 변경 전 사본을 해당 파일 옆에 보관했다.

### 화면 및 검증

- 시작: `http://192.168.0.206:3000/d/metaverse-home-overview` → 201·202·203 카드 → Kafka 또는 PostgreSQL 카드 → 서비스 상세.
- 전체·서비스 화면은 10초 갱신. 사용률 40% 미만 초록, 40% 이상 60% 미만 노랑, 60% 이상 빨강. 용량(MiB/GiB) 자체에는 퍼센트 임계값을 적용하지 않는다.
- 수집 실패는 사용률 0%로 대체하지 않으며, 서비스 카드 상태는 `수집 없음`으로 구분한다.
- 206에서 세 exporter의 두 그룹 지표를 확인했고, 기존 node 대상 8개와 home-process 3개 모두 UP이다. 206 외 관리 PC의 9261 접근은 차단됐다.
- 초기 2분 관측에서 exporter 하나당 CPU 약 1.3~1.5% (CPU 코어 하나 기준), RSS 약 18~19MiB, 한 번 수집 약 0.12~0.15초였다. 실제 부하에 따라 달라지며 성능 보장 수치가 아니다.
- 해당 WSL 커널은 `/proc/PID/io`를 제공하지 않아 exporter의 부분 수집 오류 카운터가 증가한다. 요청한 CPU·PSS·프로세스 개수는 확인했으며 디스크 I/O 지표는 표시하지 않는다. 세 노드의 PSS와 프로세스 개수를 `/proc/PID/smaps_rollup` 및 실제 프로세스 목록과 대조했다.

- Grafana에서 전체 → 202 → PostgreSQL 상세 클릭과 상세 화면 새로고침을 확인했다. 대시보드 JSON 3개와 11개 소스의 대응 문서 존재를 검사했다.

### 일반 홈서버 상세 화면

199·200·204·205·206 카드는 metaverse-host-detail로 연결된다. 서버 전체 CPU·메모리·루트 디스크·네트워크를 공통 레이아웃으로 표시한다. 기존 Node Exporter Full은 보존한다. dashboards/host-detail.json을 먼저 Import하고 갱신한 dashboards/home-overview.json을 같은 UID로 덮어쓰면 적용된다. 추가 exporter 설치는 필요하지 않다.

## 206 시간 동기화 조정 — 2026-11-08

206(`DESKTOP-VTJKE95`, WSL `node206`)에서 Hyper-V 암시적 시간 보정과 `systemd-timesyncd`가 동시에 실행 중이었다. 19:25:21 KST에 실시간 시계와 `CLOCK_MONOTONIC_RAW` 경과 시간을 비교하여 약 1.077초 역행을 측정했다. 반복적인 `Time jumped backwards` 로그가 있었지만 Prometheus의 동기화 상태는 1, offset은 0이었다. 해당 지표만으로 실제 시각 정확도를 판단하지 않는다.

사용자 승인으로 206에만 다음을 적용했다.

- Windows W32Time: Manual/Stopped → Automatic/Running, 기존 도메인 가입 시작 트리거 제거. 기존 `time.windows.com` 서버와 특별 폴링 플래그 `0x9` 유지, `SpecialPollInterval=300`, `MinPollInterval=6`, `MaxPollInterval=10` 설정. 지수형 최소/최대 범위는 64~1024초이며 특별 폴링 설정은 300초다. 기존 Windows 시간 동기화 예약 작업은 변경하지 않았다.
- WSL: `systemctl disable --now systemd-timesyncd.service` 적용. `hv_utils.timesync_implicit=1` 및 모듈 값 `Y`를 유지하여 Windows 시간을 따른다. 커널 옵션과 `.wslconfig`는 변경하지 않았다.
- Prometheus(PID 51893)·Grafana(PID 222820)는 재시작하지 않았으며 전후 PID·시작 시각이 동일했다.

검증: 적용 후 125초 연속 측정에서 50ms 이상 점프 0회, 단일 샘플 최대 역방향 편차 약 0.343ms. 19:29 이후 새 역행 로그 없음, 당시 수집 대상 17개 모두 UP, Grafana health의 database=ok. 19:31:57 Windows 재동기화 성공·마지막 동기화 오류 0을 확인했다. 해당 시점 NTP 단계 오프셋은 약 -0.549초가 남아 있어 절대 시각이 완전히 수렴했다고 보지 않는다. 장시간 안정성·재부팅 후 동작은 추가 관측 대상이다.

206의 백업 위치:

- Windows: `C:\ProgramData\MetaverseDiagnostics\TimeSync\before-20261108-192812` — W32Time 레지스트리·기존 서비스/트리거 상태·시간 동기화 예약 작업 XML.
- WSL: `/var/backups/metaverse-timesync-20261108T102822Z` — 기존 활성화 상태·시간 상태·모니터링 PID·timesyncd 설정.

[Microsoft의 W32Time 자동 실행 안내](https://learn.microsoft.com/en-us/troubleshoot/windows-client/active-directory/w32time-not-start-on-workgroup)와 [Ubuntu WSL 시간 동기화 안내](https://ubuntu.com/wsl/docs/stable/explanation/time-sync/)를 참고했다. 복구 시 실행 중인 서비스에 전체 레지스트리를 무조건 덮어쓰지 말고 백업의 원래 값/트리거를 대조하여 필요한 항목만 복원한다.

## Windows IP Helper 충돌 진단

201·202·203용 [진단 코드와 등록·해제 안내](ip-helper/README.md)는 별도 Windows 작업 스케줄러를 사용한다. IP Helper PID를 추적하여 처리되지 않은 예외의 덤프와 주변 이벤트를 수집한다. 노드당 덤프 최대 3개, 공유 프로세스 거부, 디스크 여유 확인, 정상 디버거 분리를 포함한다. 기존 포트프록시 작업·서비스 복구 설정은 변경하지 않는다. 2026-11-08에 201·202 예약 작업 등록과 ProcDump 12.02의 실제 예외 감시 연결을 확인했다. 203은 사용자 수동 시험 상태이며 이 작업에서 예약 등록하지 않았다. 실제 충돌 덤프·재부팅·자동 복구 후 재연결 검증은 남아 있다.

### Discord 알림

[알림 실행 안내](alerts/README.md): 사용률 60% 이상 1분 지속은 10분 반복, 홈서버 수집 실패는 최초 한 번과 복구 한 번을 전송한다. AWS 규칙은 수집 연결 전까지 일시정지다. 웹훅 입력 후 시험 경고·복구 전송을 확인했다.

## 199~206 서비스별 알림 문맥 확장 — 2026-11-08

8대에 `process-exporter.yml`을 적용하고 `home-process`를 10초 수집한다. `install-process-exporter.sh NODE`를 대상 WSL에서 root로 실행하면 패키지·설정·읽기 권한을 준비하고 exporter만 재시작한다. 같은 폴더에 YAML과 override 파일이 필요하다. 기존 설정은 `/var/backups/metaverse-process-exporter/`에 백업한다.

| 노드 | 수집 경로 | 현재 관측한 주요 서비스 |
| --- | --- | --- |
| 199 | 192.168.0.199:9256, WSL 미러링 | Nginx·HAProxy·Tailscale |
| 200 | 192.168.0.200:9256, WSL 미러링 | Django/ASGI·Campus Jobs·Nginx·Redis·HAProxy·Cloudflared |
| 201~203 | 각 Windows:9261 → WSL:9256 | Kafka·Kafka Connect·PostgreSQL·Patroni·etcd·HAProxy |
| 204 | Windows:9261 → WSL:9256 | HAProxy, 광고 앱 배포 전 |
| 205 | Windows:9261 → WSL:9256 | exporter, 포인트 앱 배포 전 |
| 206 | 127.0.0.1:9256 | Prometheus·Grafana·플러그인·알림 중계 |

각 노드의 exporter 자체도 별도 그룹이다. 199·200의 installer는 TCP 9256에만 적용되는 WSL iptables 규칙과 재부팅 적용용 `metaverse-process-firewall.service`를 생성한다. loopback·192.168.0.206만 허용한다. 201~205의 Windows TCP 9261은 206만 허용하며 기존 1분 예약 작업으로 갱신한다. 206은 외부 포트를 추가하지 않는다.

204·205 런타임에는 노드별 services뿐 아니라 services 목록의 process-exporter 정의도 필요하다. 저장소 `ports.json`에 둘 다 포함했다. Windows 방화벽 생성은 여전히 별도 관리다. `prometheus-process-job.yml`은 기존 같은 이름 job과 교체·병합하며 전체 설정을 덮어쓰지 않는다.

자원 경고에 관측 시점 서비스별 CPU·PSS 비율을 붙인다. 최대 8개 그룹을 표시하며 조회 실패도 기본 경고를 막지 않는다. 상세 계산과 제한은 `alerts/README.md`를 따른다. 204·205 앱 배포 시 실제 프로세스 매칭과 배포 전 문구를 갱신해야 한다. Windows 전체 및 별도 Docker Desktop VM은 이 수집 범위 밖이다.

검증: Prometheus 설정 검사 통과, node 8개 + home-process 8개 모두 UP, 8대의 CPU·PSS 쿼리 결과 확인, 알림 단위 검사 11개 통과, 실제 시험 경고·복구 HTTP 200 확인. 앱·Kafka·PostgreSQL은 재시작하지 않았다. 재부팅 시험은 하지 않았다. 지정 routing-doc-sync 분석기 부재로 AST·수동 문서 대조를 사용했으며 지정 분석기 검증은 미완료다.
