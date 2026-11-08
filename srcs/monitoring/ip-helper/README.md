# IP Helper 충돌 진단 — Windows 201·202·203

Windows의 `iphlpsvc` 충돌 증거를 모으는 코드다. **201·202는 예약 작업 등록과 실제 감시 연결을 확인했다. 203은 사용자가 수동 감시를 시험했으며 이 작업에서 예약 작업을 등록하지 않았다.** WSL cron을 사용하지 않는다. Kafka·PostgreSQL·WSL·IP Helper의 설정과 재시작 정책도 바꾸지 않는다.

## 동작

- Windows 작업 `Metaverse-IPHelper-Diagnostics`를 SYSTEM/관리자 권한으로 실행한다. 부팅 45초 후 및 1분 주기 실행 트리거를 두고 중복 실행은 무시한다. 실제 감시 프로세스는 계속 실행되며 5초마다 종료 요청·디스크 여유를 확인한다.
- `Win32_Service`에서 IP Helper의 실제 PID와 시작 시각을 확인한다. 다른 서비스와 PID를 공유하면 중단한다. 서비스가 자동 복구되면 새 PID를 찾아 다시 붙인다.
- 사용자가 지정한 Microsoft 서명의 ProcDump를 전용 폴더로 복사한다. `-ma -e -n 1 PID 폴더`로 처리되지 않은 예외 때 전체 덤프 하나를 남긴다. 정상 상태에서 주기적으로 메모리 덤프를 만들지 않는다.
- 기존 파일을 포함하여 노드당 덤프 최대 3개, 세션 폴더 최대 20개다. 부분 덤프도 개수에 포함한다. 제한 도달·오류 시 `stop.request`를 남겨 다음 스케줄 실행에서도 수집을 재개하지 않는다. 증거를 자동 삭제하지 않는다.
- 연결 전 여유 공간은 최소 5GiB 및 `프로세스 PrivateBytes × 2 + 1GiB` 중 큰 값이 필요하다. 감시 중 2GiB 미만이면 정상 분리를 요청한다. **이는 공간 보장이 아니다.** 전체 덤프는 PrivateBytes보다 클 수 있고 쓰기 도중 공간이 빠르게 감소할 수 있다.
- 연결 전·종료 후 스냅샷에 서비스, 네트워크 프로필, IPv4, portproxy, 기존 포트 갱신 작업 상태, `last-run.json`, 최근 15분 이벤트(로그별 최대 200개)를 남긴다. Application/System/NetworkProfile/WindowsUpdate/TaskScheduler 로그를 조회한다. 비활성 로그를 자동 활성화하지 않으므로 이전에 기록되지 않은 이력은 확보할 수 없다.
- 디버거 로그·스냅샷·상태는 `C:\ProgramData\MetaverseDiagnostics\IPHelper`에 보관한다. 새 런타임 폴더는 Administrators·SYSTEM만 접근한다. 덤프에는 메모리상의 민감 정보가 포함될 수 있어 Git에 넣거나 외부로 자동 전송하지 않는다.

## 준비 및 등록

201·202·203 **각 PC의 관리자 Windows PowerShell**에서 실행한다. 소스 파일을 복사한 폴더로 이동한다. 노드마다 `-Node`만 바꾼다.

1. [Microsoft ProcDump](https://learn.microsoft.com/en-us/sysinternals/downloads/procdump)의 라이선스와 실행 파일을 준비한다. 자동 다운로드는 하지 않는다. 최신 공식 지원 목록은 Windows 11 이상이므로 **Windows 10에서 사용 가능한 버전과 실제 동작을 별도 확인해야 한다.** 유효한 Microsoft 서명은 호환성을 보장하지 않는다. 임의 다운로드 사이트의 실행 파일을 사용하지 않는다.
2. 실제 `procdump64.exe` 경로를 지정한다. `-AcceptEula`는 Sysinternals 라이선스 동의를 뜻한다.

```powershell
# 예시: 경로를 실제 파일 위치로 변경. 202·203에서는 Node 값도 변경.
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\manage-iphelper-task.ps1 -Action Register -Node 201 `
    -ProcDumpPath 'C:\Tools\ProcDump\procdump64.exe' -AcceptEula

.\manage-iphelper-task.ps1 -Action Status
```

등록 후 `status.json`과 `captures\<시간-PID>\procdump.stdout.log`, `procdump.stderr.log`에서 **실제 디버거 연결 여부**를 확인한다. 예약 작업의 Running 상태만으로 연결 성공을 판정하지 않는다. 호환성·권한 오류 시 중단되며 강제로 재시도하지 않는다. 공유 서비스 호스트이거나 다른 ProcDump가 실행 중이면 등록/연결을 거부한다.

서비스 장애를 일부러 발생시키거나 Windows를 재부팅하는 검증은 포함하지 않는다. 덤프 생성 중 대상 프로세스에 짧은 정지가 생길 수 있다. 오류 코드만으로 원인을 확정하지 않고, 실제 덤프가 생기면 WinDbg로 예외 스택과 모듈을 분석한다.

## 해제 및 재등록

```powershell
.\manage-iphelper-task.ps1 -Action Remove
```

작업을 비활성화하고 중지 요청 파일을 쓴다. 감시기가 Microsoft의 `-cancel PID`로 ProcDump를 정상 분리한 뒤 예약 작업을 삭제한다. 이 명령은 같은 PID를 감시하는 모든 ProcDump에 영향을 주므로 이 진단 중 다른 ProcDump를 같은 대상에 추가하지 않는다. `Stop-Process`, `Stop-Service`, `Stop-ScheduledTask`로 강제 종료하지 않는다. 정상 종료 대기 시간이 초과하면 비활성화된 작업과 증거를 보존하고 오류를 알린다. 로그 확인 후 Remove를 다시 실행한다.

덤프·로그·실행 파일은 삭제하지 않는다. 원인을 확인한 뒤 Register를 다시 실행하면 중지 요청을 해제하지만 기존 덤프/세션 제한은 유지한다. 한도에 도달했다면 증거를 별도로 보관하고 운영자가 후속 수집 여부를 결정해야 한다.

## 로컬 검사와 한계

```powershell
powershell.exe -NoProfile -File .\test-iphelper.ps1
```

모의 검사 대상: 수집 한도·디스크 여유·공유 PID 거부·중지 요청·복구 PID 변경·JSON 상태 교체. 테스트는 실제 서비스/예약 작업/디버거를 조작하지 않는다. 실제 충돌 덤프 생성·재부팅 후 동작·스크립트의 정상 분리 검증은 미실시다.

2026-11-08 로컬 검사: PowerShell 5.1·7에서 구문 검사 및 모의 검사 16개 통과. 새 소스 4개와 파일별 라우팅 문서 4개의 대응을 확인했다.

지정된 `routing-doc-sync`/`sync-powershell.ps1` 분석기는 현재 환경에서 찾지 못했다. 네이티브 PowerShell AST 구문 검사와 함수/입력/참조·문서 수동 대조로 보완하며, 지정 분석기 검증을 완료했다고 간주하지 않는다.

## 실제 등록 확인 — 2026-11-08 19:20 KST

- 201 (`DESKTOP-VOE0TP7`, IP Helper PID 5496), 202 (`DESKTOP-4G5JJK3`, PID 4404)에 등록했다. 둘 다 단독 svchost이며 PID는 확인 당시 값이다.
- Microsoft 서명 Valid, ProcDump 12.02, SHA256 `22C2A2B09ADE73A342A18DAB838354385F73FC98E324B9903FD61FFF949C5124`를 확인했다. 원본 파일명 메타데이터는 확장자 없는 `procdump`도 허용한다. 경로 검사에서는 숨김 `ProgramData`를 `Get-Item -Force`로 조회한다.
- SYSTEM 작업 Running, 부팅 45초 지연·1분 재실행 트리거·중복 무시를 확인했다. 실제 감시 로그의 `Unhandled`, 대상 PID 일치, `Kill after dump: Disabled`, 대기 메시지를 확인했다. 현재 덤프는 두 노드 모두 0개다.
- 서비스는 등록 전후 같은 PID로 Running이다. 런타임 ACL은 SYSTEM·Administrators만 FullControl이다. 강제 충돌·서비스 재시작·재부팅은 하지 않았다.
- ProcDump 표준 출력은 해당 버전에서 UTF-16LE다. 실행 중인 로그를 읽을 때 `Get-Content -Encoding Unicode`를 사용한다. 표준 오류 파일에는 버전 배너가 출력될 수 있어 파일 존재만으로 오류라고 판단하지 않는다.
- 설치용 스크립트는 각 노드의 `C:\Users\Playdata\Tools\IPHelperSetup`, 실행본·증거는 위 ProgramData 런타임에 있다. 프로세스 한정 `-ExecutionPolicy Bypass`로 설치했으며 시스템 실행 정책은 변경하지 않았다.
