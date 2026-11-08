# ip-helper/test-iphelper.ps1

소스: `srcs/monitoring/ip-helper/test-iphelper.ps1`.

## 파일·함수·입력·선언 조건

PowerShell 5.1 이상, 사용자 입력 없음. `watch-iphelper.ps1 -FunctionsOnly`를 불러온다. `Assert-Equal`은 Actual/Expected/Name을 받아 검증한다. 테스트용 `Get-CimInstance`(ClassName/Filter), `Get-Process`(Id/ErrorAction)는 서비스 조회를 모의 구현한다.

## 참조·검사 범위

`Get-CaptureDecision`의 한도·디스크·공유 PID·중지, `Get-IPHelperTarget`의 PID 변경/중지, `Write-DiagnosticJson`의 교체·중첩 필드·임시 파일 정리를 검사한다. 소스 폴더 아래 GUID 테스트 폴더와 정해진 JSON 파일만 생성·삭제한다. 재귀 삭제, 서비스/예약 작업 변경, 네트워크, 실제 디버거 실행은 없다.

## 문서 대조

README의 로컬 검사 명령과 한계에 대응한다. 지정 분석기는 부재다. 이 테스트 통과는 실제 서버의 ProcDump 부착·덤프 확보를 입증하지 않는다.
