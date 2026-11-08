# Windows → WSL 포트 프록시

대상 Windows PC에서 실행하는 TCP/IPv4 포트 전달 스크립트다. 원격 배포나 서버 설치는 하지 않는다. [파일 지도](../../../docs/conf-routing/set-up/windows-portproxy/README.md) · [포트 기준](../../../docs/security/ports.md)

## 실행 전

- WSL 배포판 소유 사용자의 관리자 Windows PowerShell 5.1 이상에서 실행한다.
- 선택한 노드의 `listenAddress`가 실행 PC에 있어야 한다. 모든 주소에 수신하는 `0.0.0.0` 대신 설정에 지정한 LAN IP만 사용한다.
- 해당 사용자의 WSL2 배포판이 이미 실행 중이어야 한다. 중지 상태면 안내 후 실패하며 자동 시작하지 않는다.
- IP Helper(`iphlpsvc`)가 실행 중이어야 한다. 서비스 시작·설치·설정은 자동으로 하지 않는다.
- WSL 내부 서비스가 WSL IP로 접근 가능한 주소에서 수신해야 한다. localhost 전용 수신이면 연결되지 않을 수 있다.
- 방화벽·Linux SSH 설치·시작 작업·전원·메모리 설정은 별도 준비한다. 이 스크립트는 이를 변경하지 않는다.

## 실행

실행 스크립트와 검토한 JSON 파일을 해당 Windows PC에 준비한다. 다음은 **.201에서 실행하는 예**다. 관리 PC에서 이 명령을 실행한다고 .201로 원격 접속하지 않는다.

```powershell
# 현재 Windows에 등록된 규칙만 조회한다. JSON과 WSL 조회는 필요 없다.
.\portproxy.ps1

# 예시를 실제 적용 목록으로 복사하고, 해당 노드에 배치할 서비스만 남긴다.
Copy-Item .\ports.example.json .\ports.local.json

# 등록 예정·동일·목적지 IP 갱신·충돌 여부를 확인한다. 변경하지 않는다.
.\portproxy.ps1 -Mode Check -ConfigPath .\ports.local.json -Node 1

# 검토한 노드의 규칙을 등록·갱신한다.
.\portproxy.ps1 -Mode Apply -ConfigPath .\ports.local.json -Node 1
```

`-Node`는 JSON의 문자열 `id`다. 노드 1~6 예시는 각각 `.201~.206`에 대응한다. 해당 PC에서 해당 노드만 한 번에 실행한다. 모든 노드를 순회하는 원격 접속 기능은 없다. 실행 코드에는 이 IP나 서비스 포트를 고정하지 않는다.

`Show`는 현재 모든 유형의 기존 portproxy 규칙을 보여준다. `Check`와 `Apply`는 `-ConfigPath`, `-Node`가 필수다. Check에서 충돌은 `Action=Conflict`로 출력하며 설정 변경은 없다. Apply는 충돌이 하나라도 있으면 전체 변경을 시작하지 않고 종료 코드 1을 반환한다. 기타 입력·명령·검증 오류도 종료 코드 1이다.

## 초기 설정

JSON은 `schemaVersion: 1`, `services`, `nodes`로 구성한다. services는 `name`, `listenPort`, `connectPort`, nodes는 `id`, `listenAddress`, `distribution`, `services`를 사용한다. 알 수 없는 필드·서비스 참조, 중복 노드 ID/IP·노드 내 수신 포트, 잘못된 포트·주소는 거부한다.

| 노드 | Windows IP | 예시의 서비스 |
| --- | --- | --- |
| 1~3 | 192.168.0.201~203 | 아래 11개 전체 |
| 4~6 | 192.168.0.204~206 | SSH만 |

| 서비스 이름 | Windows → WSL |
| --- | --- |
| ssh | 27 → 22 |
| kafka-broker | 9097 → 9092 |
| kafka-controller | 9098 → 9093 |
| kafka-connect | 8088 → 8083 |
| postgresql | 5437 → 5432 |
| patroni | 8013 → 8008 |
| etcd-client | 2384 → 2379 |
| etcd-peer | 2385 → 2380 |
| haproxy-write | 5005 → 5000 |
| haproxy-read | 5006 → 5001 |
| haproxy-stats | 7005 → 7000 |

예시는 세 클러스터 노드에 모든 구성요소를 배치하는 경우의 목록이다. 실제 Patroni·etcd·HAProxy 배치를 확인하고, 사용하지 않는 항목은 각 노드의 services에서 빼고 적용한다. 예시 파일은 자동 선택되지 않는다. `.199`, `.200` 및 미정인 광고·포인트 동기화·모니터링·Jenkins 포트는 넣지 않았다.

## 이후 확장

1. services 배열에 고유한 서비스 이름과 최종 포트 쌍을 추가한다.
2. 사용할 노드의 services 배열에 그 이름을 넣는다.
3. 새 노드는 nodes 배열에 고유 ID·LAN IP·배포판·서비스 목록을 추가한다.
4. 대상 PC에서 Check 후 Apply한다.

포트에 5를 더하는 계산은 실행 중 하지 않는다. HTTP/HTTPS를 추가할 때는 80→80, 443→443을 명시한다. 프로토콜은 TCP로 고정이며 UDP는 지원하지 않는다. 노드 IP나 수신 포트를 변경해도 예전 규칙을 자동 삭제하지 않는다. 기존 수신 규칙 정리는 별도 검토가 필요하다.

## 기존 규칙과 재실행

- 현재 WSL에서 Windows LAN IP로 향하는 IPv4 경로의 출발지 주소를 조회한다. IP를 하나로 확정할 수 없으면 중단한다.
- 동일한 수신 IP·포트·목적지 IP·포트면 변경하지 않는다.
- **JSON에 지정한 수신 IP·포트는 이번 적용의 관리 대상으로 간주한다.** 기존 목적지 포트가 같고 목적지 IP만 다르면 해당 IP를 현재 WSL IP로 갱신한다. 기존 규칙을 누가 만들었는지 추적하는 별도 소유권 기록은 없다. Check의 Previous를 먼저 검토한다.
- 기존 목적지 포트가 다르거나 전체 주소 수신 규칙·다른 유형의 규칙·다른 TCP 수신자와 충돌하면 중단한다. 구성에 없는 규칙은 유지하고 전체 reset/delete를 호출하지 않는다.
- 적용 중 WSL IP나 처리할 규칙이 달라졌으면 중단한다. 앞서 성공한 변경은 유지하며 자동 롤백하지 않는다. 출력된 결과와 Show를 확인하고 다시 실행한다.
- WSL 중지 검사는 Linux 조회 직전에 한다. 검사와 조회 사이에 다른 작업이 WSL을 중지하는 경쟁 상황까지 원자적으로 막지는 못한다. 실행 중 WSL 재시작과 동시 portproxy 변경을 피한다.

## 결과 해석

Apply 결과의 `RuleVerified=true`는 Windows의 영속 규칙 저장값을 다시 읽어 일치함을 확인한 것이다. `BackendTcpReachable`은 Windows에서 WSL 목적지까지 최대 1.5초 TCP 연결 검사 결과다. 서비스가 아직 설치되지 않았다면 규칙 등록은 성공하고 연결은 false일 수 있다.

이 검사는 실제 Windows 수신 포트를 통한 다른 PC의 접속, 방화벽, Kafka 프로토콜·DB 인증·클러스터 상태를 검증하지 않는다. 규칙 저장 성공을 전체 통신 성공으로 판단하지 않는다. 외부 접속과 재부팅 후 갱신은 별도로 검증한다. 자동 갱신 예약 작업은 생성하지 않으므로 WSL IP 변경 후 다시 실행해야 한다.

## 로컬 검증

```powershell
# 네이티브 실행·레지스트리 변경·원격 접속 없이 메모리 모형으로 검사한다.
powershell.exe -NoProfile -File .\test-portproxy.ps1
```

2026-11-04 Windows PowerShell 5.1과 PowerShell 7에서 모의 검사 41개가 각각 통과했다. 서비스·노드 추가, 80/443 유지, 실행 중 WSL IP 변경 중단도 포함한다. 소스 4개와 대응 문서 4개 및 상대 링크를 확인했고 PowerShell 명시 참조를 분석기로 대조했다.

## 서버 적용 기록 (2026-11-04)

노드 1~4에 적용했다. 아래 WSL IP는 검증 당시 값이며 재시작 후 달라질 수 있다. 노드 5~6에는 적용하지 않았다.

| 노드 | Windows LAN IP | 검증 당시 WSL IP | 등록 규칙 수 | 관리 PC에서 SSH 27 접속 |
| --- | --- | --- | --- | --- |
| 1 | 192.168.0.201 | 172.29.48.62 | 11 | Ubuntu의 playdata로 접속 성공 |
| 2 | 192.168.0.202 | 172.27.27.170 | 11 | Ubuntu의 playdata로 접속 성공 |
| 3 | 192.168.0.203 | 172.30.249.184 | 11 | Ubuntu의 playdata로 접속 성공 |
| 4 | 192.168.0.204 | 172.23.178.239 | 1 (SSH) | Ubuntu의 playdata로 접속 성공 |

각 Windows의 `C:\Users\Playdata\portproxy-run-20261104-mw27mb13`에 스크립트와 예시 JSON을 배치하고 해당 노드 번호로 Check → Apply → Check를 실행했다. 프로세스에만 RemoteSigned 실행 정책을 지정했으며 영구 실행 정책은 변경하지 않았다. 적용 후 총 34개 규칙의 저장값이 일치했고 재검사 결과는 모두 Unchanged였다. 지정한 LAN IP의 Windows 수신 포트도 확인했다.

SSH 준비는 프록시 스크립트와 별도로 수행했다. 네 WSL에 OpenSSH 서버를 설치하고 기존 배포 공개키를 playdata의 authorized_keys에 등록했으며 ssh.service를 활성화했다. Windows SSH 22는 유지하고 WSL SSH 22로 향하는 Windows 27 전달을 추가했다. 관리 PC에서는 기존 Windows SSH 경로로 확인한 WSL 호스트 키를 known_hosts에 등록한 뒤 엄격한 호스트 키 확인을 유지하여 접속했다. 네 노드 모두 ssh.service는 active, systemd 상태는 running, Python은 3.12.3으로 확인됐다.

사용자 승인에 따라 .201·.202·.204의 사용자 .wslconfig에 `[general]`의 `instanceIdleTimeout=-1`을 수동으로 설정하고 WSL을 재시작했다. .203에는 기존에 같은 설정이 있었다. 이 설정 작업은 프록시 스크립트에 포함하지 않았다.

SSH 목적지는 네 노드 모두 TCP 연결에 성공했다. 노드 1~3의 나머지 10개 목적지는 검사 시 TCP 연결에 실패했으므로 Kafka·PostgreSQL 등 클러스터 서비스의 동작까지 확인된 것은 아니다. Windows 재부팅 후 WSL 자동 시작 작업과 프록시 자동 갱신 작업은 등록하지 않았다. 재부팅 검증·클러스터 통신 검증도 수행하지 않았다.

공식 참고: [WSL 네트워크](https://learn.microsoft.com/en-us/windows/wsl/networking), [netsh portproxy](https://learn.microsoft.com/en-us/windows-server/administration/windows-commands/netsh-interface#portproxy).
