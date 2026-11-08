# refresh-portproxy.ps1

소스: `srcs/monitoring/refresh-portproxy.ps1`.

- PowerShell 5.1 이상, 스크립트 입력 `Node`는 필수이며 201~206만 허용한다. 자체 함수는 없다.
- 런타임 폴더의 공통 `portproxy.ps1`을 dot-source하며 `-Node`를 전달해 호출자의 입력을 보존한다. 같은 폴더의 `ports.json`을 사용한다.
- `Read-ProxyConfig` → `Assert-ProxyHost` → 실행 중 배포판 검사 → `Invoke-PortProxy Apply` 순서다. 중지된 WSL은 시작하지 않고 skipped 상태로 기록한다.
- 목적지 TCP 연결 실패는 오류로 기록한다. 기존 공통 코드의 충돌 검사·미지정 규칙 보존을 따른다.
- `last-run.json`은 마지막 UTC 시각, 노드, 상태, 정상 시 규칙 결과, 오류 시 메시지를 저장한다. 정상/건너뛰기는 exit 0, 오류는 exit 1이다. Windows 관리자 권한과 해당 사용자의 WSL 등록이 필요하다.
- 구문 검사·실제 예약 실행은 확인했으며 지정 분석기의 7개 항목 출력은 도구 누락으로 미확인이다.
