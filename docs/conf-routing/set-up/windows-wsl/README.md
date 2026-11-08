# Windows WSL 라우팅

WSL 설치·배포·진단, 키 인증, 이전 비밀번호 인증 도우미와 테스트를 묶는다. 현재 호출되는 키 인증과 보관된 askpass 경로를 구분한다.

[통합 라우팅](../../ROUTING-README.md)

## 1:1 대응

소스 기준 폴더: `srcs/set-up/windows-wsl/`. 그 아래 상대 폴더와 파일명을 유지하고 `files/` 아래에 `.md`를 덧붙인다. README·숨김 파일·설정·테스트도 포함한다. 이 목록 문서는 1:1 문서 수에 포함하지 않는다.

| 소스 | 대응 문서 |
| --- | --- |
| [deploy-wsl.ps1](../../../../srcs/set-up/windows-wsl/deploy-wsl.ps1) | [deploy-wsl.ps1.md](files/deploy-wsl.ps1.md) |
| [deployment-output.ps1](../../../../srcs/set-up/windows-wsl/deployment-output.ps1) | [deployment-output.ps1.md](files/deployment-output.ps1.md) |
| [inspect-wsl.ps1](../../../../srcs/set-up/windows-wsl/inspect-wsl.ps1) | [inspect-wsl.ps1.md](files/inspect-wsl.ps1.md) |
| [install-wsl.ps1](../../../../srcs/set-up/windows-wsl/install-wsl.ps1) | [install-wsl.ps1.md](files/install-wsl.ps1.md) |
| [README.md](../../../../srcs/set-up/windows-wsl/README.md) | [README.md.md](files/README.md.md) |
| [save-ssh-password.ps1](../../../../srcs/set-up/windows-wsl/save-ssh-password.ps1) | [save-ssh-password.ps1.md](files/save-ssh-password.ps1.md) |
| [set-up.ps1](../../../../srcs/set-up/windows-wsl/set-up.ps1) | [set-up.ps1.md](files/set-up.ps1.md) |
| [ssh-askpass.cs](../../../../srcs/set-up/windows-wsl/ssh-askpass.cs) | [ssh-askpass.cs.md](files/ssh-askpass.cs.md) |
| [ssh-key.ps1](../../../../srcs/set-up/windows-wsl/ssh-key.ps1) | [ssh-key.ps1.md](files/ssh-key.ps1.md) |
| [ssh-password.ps1](../../../../srcs/set-up/windows-wsl/ssh-password.ps1) | [ssh-password.ps1.md](files/ssh-password.ps1.md) |
| [test-deploy-flow.ps1](../../../../srcs/set-up/windows-wsl/test-deploy-flow.ps1) | [test-deploy-flow.ps1.md](files/test-deploy-flow.ps1.md) |
| [test-linux-initialization.ps1](../../../../srcs/set-up/windows-wsl/test-linux-initialization.ps1) | [test-linux-initialization.ps1.md](files/test-linux-initialization.ps1.md) |
| [test-password-auth.ps1](../../../../srcs/set-up/windows-wsl/test-password-auth.ps1) | [test-password-auth.ps1.md](files/test-password-auth.ps1.md) |
| [test-ssh-key.ps1](../../../../srcs/set-up/windows-wsl/test-ssh-key.ps1) | [test-ssh-key.ps1.md](files/test-ssh-key.ps1.md) |
| [test-wsl-reboot.ps1](../../../../srcs/set-up/windows-wsl/test-wsl-reboot.ps1) | [test-wsl-reboot.ps1.md](files/test-wsl-reboot.ps1.md) |
| [test-wsl-runtime.ps1](../../../../srcs/set-up/windows-wsl/test-wsl-runtime.ps1) | [test-wsl-runtime.ps1.md](files/test-wsl-runtime.ps1.md) |

## 검증 범위

파일 대응·상대 링크를 확인하고, PowerShell은 스킬 분석기로 명시 파일·함수·입력값 참조를 대조한다. YAML/Jinja/설정·C#·README는 별도로 내용을 대조한다. 정적 문서 확인이 실제 설치·장애 시험을 대신하지 않는다.
