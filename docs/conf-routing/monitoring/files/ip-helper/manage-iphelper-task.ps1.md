# ip-helper/manage-iphelper-task.ps1

소스: `srcs/monitoring/ip-helper/manage-iphelper-task.ps1`.

## 파일·함수·입력·선언 조건

Windows PowerShell 5.1 이상, 관리자 필수. 별도 함수 선언 없이 `Action` 분기로 동작한다.

| 입력 | 상세 |
| --- | --- |
| `Action` | 필수, Register / Status / Remove |
| `Node` | 201 / 202 / 203. Register에서 필수이며 현재 LAN 주소와 대조 |
| `ProcDumpPath` | Register에서 필요한 로컬 ProcDump 실행 파일 경로 |
| `AcceptEula` | Register에서 필요한 Sysinternals 라이선스 동의 |

## 참조 관계

`watch-iphelper.ps1`을 함수 전용으로 불러와 서명·서비스 검증과 JSON 기록을 사용한다. 런타임은 `C:\ProgramData\MetaverseDiagnostics\IPHelper`. 실행 코드/바이너리/구성을 보관하고 관리자·SYSTEM 접근으로 제한한다. 경로의 reparse point 및 기존 비관리 런타임/예약 작업은 거부한다.

- Register: 실행 중 다른 ProcDump 거부, SYSTEM 서비스 계정으로 부팅+1분 트리거 등록, IgnoreNew, 실행시간 제한 없음. 기존 작업을 덮어쓰지 않는다. 기존 증거는 보존하고 중지 요청만 해제한다.
- Status: 예약 작업, JSON 상태 및 덤프 목록 조회.
- Remove: 작업 비활성화, stop.request 기록, 최대 55초 정상 종료 대기, 잔여 ProcDump 검사 후 작업 제거. 증거/실행 파일은 보존한다. 강제 프로세스/서비스 종료 없음.

## 문서 대조

`ip-helper/README.md`의 입력·등록·해제·제한과 대조했다. 숨김 ProgramData 경로 검사에 `Get-Item -Force`를 사용한다. 지정 PowerShell 분석기가 없으므로 네이티브 AST와 수동 대조로 보완했다. 2026-11-08에 201·202의 실제 등록·SYSTEM 실행·감시 연결을 확인했다. 실제 재부팅/해제 검증은 미실시다.
