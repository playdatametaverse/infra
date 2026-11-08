# Windows SSH 라우팅

Windows SSH 설치·원격 방화벽 준비 코드와 테스트를 묶는다. 서비스별 신규 방화벽 계획이나 Windows 포트 프록시 구현 문서가 아니다.

[통합 라우팅](../../ROUTING-README.md)

## 1:1 대응

소스 기준 폴더: `srcs/set-up/windows-ssh/`. 그 아래 상대 폴더와 파일명을 유지하고 `files/` 아래에 `.md`를 덧붙인다. README·숨김 파일·설정·테스트도 포함한다. 이 목록 문서는 1:1 문서 수에 포함하지 않는다.

| 소스 | 대응 문서 |
| --- | --- |
| [firewall-common.ps1](../../../../srcs/set-up/windows-ssh/firewall-common.ps1) | [firewall-common.ps1.md](files/firewall-common.ps1.md) |
| [firewall.ps1](../../../../srcs/set-up/windows-ssh/firewall.ps1) | [firewall.ps1.md](files/firewall.ps1.md) |
| [install-sshd.ps1](../../../../srcs/set-up/windows-ssh/install-sshd.ps1) | [install-sshd.ps1.md](files/install-sshd.ps1.md) |
| [README.md](../../../../srcs/set-up/windows-ssh/README.md) | [README.md.md](files/README.md.md) |
| [test-firewall.ps1](../../../../srcs/set-up/windows-ssh/test-firewall.ps1) | [test-firewall.ps1.md](files/test-firewall.ps1.md) |

## 검증 범위

파일 대응·상대 링크를 확인하고, PowerShell은 스킬 분석기로 명시 파일·함수·입력값 참조를 대조한다. YAML/Jinja/설정·C#·README는 별도로 내용을 대조한다. 정적 문서 확인이 실제 설치·장애 시험을 대신하지 않는다.
