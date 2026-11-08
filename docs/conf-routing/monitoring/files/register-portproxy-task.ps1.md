# register-portproxy-task.ps1

소스: `srcs/monitoring/register-portproxy-task.ps1`.

- PowerShell 5.1 이상, 관리자 실행 필수. 자체 함수는 없다.
- 필수 입력 `Node`: 201~206. 선택 입력 `ProxyScript`: 기본 `../set-up/windows-portproxy/portproxy.ps1`, 공통 구현의 실제 경로.
- 공통 코드를 dot-source하여 설정·호스트·WSL·충돌을 Check로 검증한다. 등록 시 WSL은 실행 중이어야 한다.
- `C:\ProgramData\MetaverseMonitoring`을 만들고 재분석 지점 디렉터리를 거부한다. Administrators·SYSTEM ACL을 설정한 뒤 runner·JSON·공통 구현을 복사한다.
- 현재 WSL 소유 사용자의 S4U/Highest 작업 `Metaverse-Monitoring-PortProxy`를 등록한다. 동일 이름의 기존 작업은 관리용 Description이 일치할 때만 갱신한다.
- 트리거는 매분 반복, 부팅 45초 후, 해당 사용자 로그인이다. 중복 실행 무시, 제한 시간 3분, 배터리에서도 실행, 누락 시 가능한 시각에 실행하도록 설정한다.
- 등록 후 즉시 Start-ScheduledTask를 요청한다. 반환된 Running 상태는 완료가 아니며 Get-ScheduledTaskInfo 및 last-run.json을 확인해야 한다.
- 방화벽, 기존 포트프록시 외 서비스, WSL 시작 작업은 변경하지 않는다. 지정 분석기 검증은 도구 누락으로 미완료다.
