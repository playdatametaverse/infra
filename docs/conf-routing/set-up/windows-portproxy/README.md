# Windows 포트 프록시 라우팅

[통합 라우팅](../../ROUTING-README.md) · [실행 안내](../../../../srcs/set-up/windows-portproxy/README.md)

Windows에서 현재 사용자의 실행 중인 WSL2로 TCP/IPv4 포트를 전달한다. 자동 WSL 시작, 원격 배포, 방화벽·시작 작업 등록은 포함하지 않는다.

## 1:1 대응

소스 기준은 `srcs/set-up/windows-portproxy/`다. 각 소스의 이름과 확장자를 유지하고 `files/` 아래에 `.md`를 덧붙인다.

| 소스 | 대응 문서 |
| --- | --- |
| [portproxy.ps1](../../../../srcs/set-up/windows-portproxy/portproxy.ps1) | [portproxy.ps1.md](files/portproxy.ps1.md) |
| [ports.example.json](../../../../srcs/set-up/windows-portproxy/ports.example.json) | [ports.example.json.md](files/ports.example.json.md) |
| [README.md](../../../../srcs/set-up/windows-portproxy/README.md) | [README.md.md](files/README.md.md) |
| [test-portproxy.ps1](../../../../srcs/set-up/windows-portproxy/test-portproxy.ps1) | [test-portproxy.ps1.md](files/test-portproxy.ps1.md) |

## 검증 범위

PowerShell 5.1·7의 모의 검사, PowerShell 분석기의 7개 항목과 명시 참조, JSON/파일 대응·상대 링크를 확인한다. 모의 검사는 netsh·WSL·레지스트리·실제 네트워크를 변경하지 않는다. 2026-11-04 노드 1~4에 실제 적용했고 관리 PC에서 SSH 27을 통한 WSL 접속을 확인했다. 클러스터 서비스 통신과 재부팅 후 동작은 미검증이며 상세 결과는 소스 README의 서버 적용 기록을 참고한다.
