# ip-helper/watch-iphelper.ps1

소스: `srcs/monitoring/ip-helper/watch-iphelper.ps1`.

## 파일·입력·선언 조건

Windows PowerShell 5.1 이상. 런타임 폴더의 `config.json`, `procdump64.exe`를 사용한다. 스크립트 입력 `FunctionsOnly`는 함수 정의만 불러오는 테스트/등록용 스위치다. 일반 실행은 `Start-IPHelperWatch`를 호출한다. 실제 실행은 관리자/SYSTEM, Microsoft 서명 ProcDump, 201~203 LAN 주소 및 단독 IP Helper svchost를 요구한다.

## 함수·입력 상세

| 함수 | 입력 | 역할 |
| --- | --- | --- |
| `Get-CaptureDecision` | DumpCount, SessionCount, FreeBytes, PrivateBytes, Services, StopRequested | 중지·3개 덤프·20개 세션·공유 서비스·디스크 여유에 따른 수집 허용 판단 |
| `Write-DiagnosticJson` | Path, Value | UTF-8 임시 파일 작성 후 동일 볼륨 원자적 교체 |
| `Assert-ProcDump` | Path | Authenticode Microsoft 서명 및 원본 실행 파일명 확인. 확장자 없는 procdump 메타데이터도 허용 |
| `Get-IPHelperTarget` | 없음 | 현재 서비스 PID·시작 시각·PrivateBytes·공유 서비스 조회 |
| `Save-DiagnosticSnapshot` | Folder, Label, Target | 서비스·네트워크·포트프록시·작업 및 제한된 이벤트 스냅샷. 조회 실패는 해당 필드에 기록 |
| `Stop-OurCapture` | Capture, TargetId, ProcDump | `-cancel` 정상 분리, 최대 30초 대기. 강제 종료 없음 |
| `Start-IPHelperWatch` | 없음 | 전역 mutex, 런타임 검증, PID 재탐색, 예외 덤프 감시, 상태·중지 기록 및 finally 분리 |

## 참조 관계·문서 대조

`manage-iphelper-task.ps1`이 이 파일을 복사하고 예약 작업으로 실행한다. `test-iphelper.ps1`은 함수 전용으로 불러온다. 기존 `Metaverse-Monitoring-PortProxy` 작업/상태 파일은 읽기만 한다. 최근 이벤트는 로그별 최대 200개이며 비활성 로그를 켜지 않는다. `README.md`의 수집 제한·정상 해제 설명과 대조했다. AST 구문/함수 확인으로 보완했으며 지정 `sync-powershell.ps1`은 부재로 실행하지 못했다. 실제 부착 및 덤프 생성 완료를 의미하지 않는다.
