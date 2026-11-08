# portproxy.ps1

소스: `srcs/set-up/windows-portproxy/portproxy.ps1`. [실행 안내](../../../../../srcs/set-up/windows-portproxy/README.md).

## 입력과 선언

- `srcs/set-up/windows-portproxy/portproxy.ps1::<script>::$Mode`: Show(기본), Check, Apply.
- `srcs/set-up/windows-portproxy/portproxy.ps1::<script>::$ConfigPath`: Check/Apply에서 명시할 JSON 경로.
- `srcs/set-up/windows-portproxy/portproxy.ps1::<script>::$Node`: JSON의 노드 ID. Check/Apply에서 필수.
- PowerShell 5.1 이상. 직접 실행은 Stop·StrictMode를 사용하고 오류 시 종료 코드 1. dot-source는 함수 정의만 한다.

## 함수와 흐름

| 명시 참조 | 역할 |
| --- | --- |
| `srcs/set-up/windows-portproxy/portproxy.ps1::Assert-ProxyIPv4` | 단일 IPv4 형식·사용 가능 주소 검사 |
| `srcs/set-up/windows-portproxy/portproxy.ps1::Assert-ProxyFields` | 설정의 필수 필드·오타 검사 |
| `srcs/set-up/windows-portproxy/portproxy.ps1::Read-ProxyConfig` | JSON 전체 검증 및 노드별 서비스 선택 |
| `srcs/set-up/windows-portproxy/portproxy.ps1::Invoke-ProxyNative` | 네이티브 인수 전달·종료 코드·UTF-8 처리 |
| `srcs/set-up/windows-portproxy/portproxy.ps1::Get-ProxyRules` | 네 유형의 영속 portproxy 레지스트리 읽기 |
| `srcs/set-up/windows-portproxy/portproxy.ps1::Assert-ProxyHost` | 관리자·현재 PC 주소·IP Helper·사용자 WSL2 등록 검사 |
| `srcs/set-up/windows-portproxy/portproxy.ps1::Get-ProxyWslAddress` | 실행 중 여부 확인 후 IPv4 경로 출발지 주소 선택 |
| `srcs/set-up/windows-portproxy/portproxy.ps1::Get-ProxyListeners` | TCP 수신 목록 조회 |
| `srcs/set-up/windows-portproxy/portproxy.ps1::Get-ProxyPlan` | Add/Unchanged/Update/Conflict 계산 |
| `srcs/set-up/windows-portproxy/portproxy.ps1::Set-ProxyRule` | netsh add/set v4tov4 수행 |
| `srcs/set-up/windows-portproxy/portproxy.ps1::Test-ProxyBackend` | 목적지 TCP 연결 검사 |
| `srcs/set-up/windows-portproxy/portproxy.ps1::Invoke-PortProxy` | 모드 분기·전체 충돌 검사·상태 재검사·저장 검증 |

Show는 기존 규칙만 반환한다. Check/Apply는 JSON → 호스트 검사 → WSL IP → 차이 계산 순서다. Check는 차이를 반환하고, Apply는 충돌이 없을 때 각 규칙을 재검사·적용·조회 검증한다.

같은 수신 키에서 목적지 포트가 같으면 IP 갱신을 허용한다. 별도 소유권 기록은 없으므로 Previous 검토가 필요하다. 미지정 규칙·기존 목적지 포트 충돌을 자동 삭제하지 않는다. 실패 전 성공한 변경은 남으며 자동 롤백은 없다. BackendTcpReachable은 WSL 목적지 검사이며 외부 LAN에서 portproxy를 통과하는 검사와 다르다.

## 한계

WSL 중지 시 자동 기동하지 않지만 상태 검사와 실제 조회 사이의 외부 동시 종료까지 잠그지는 못한다. 실제 수신 포트 개방, 재부팅 자동 갱신, 서비스 인증은 별도 검증이다. 분석기의 함수/입력 이름 일치가 원격 동작을 보증하지 않는다.
