# ssh-askpass.cs

- 대응 소스: `srcs/set-up/windows-wsl/ssh-askpass.cs`
- [원본 파일](../../../../../srcs/set-up/windows-wsl/ssh-askpass.cs) · [묶음 README](../README.md)

## 역할

이전 SSH 비밀번호 인증을 위한 C# askpass 도우미다. 현재 deploy-wsl.ps1의 키 인증 흐름에서는 호출하지 않는다.

## 클래스·입력·출력

- 클래스: WslDeployAskPass. 진입점: private static int Main(string[] args).
- args: SSH가 전달한 비밀번호 질문. WSL_DEPLOY_HOST: 허용 대상 주소.
- 현재 사용자의 LocalApplicationData/WslDeploy/playdata.dpapi를 읽는다.
- 192.168.0.1~254 주소와 지정한 playdata 계정의 질문이 일치해야 복호화한다.
- DPAPI CurrentUser와 고정 컨텍스트를 사용하며 표준출력으로 비밀번호와 줄바꿈을 반환한다.
- 성공 0, 입력 불일치·실패 1. 마지막에 복호화 바이트 배열을 지운다.

## 참조 관계

save-ssh-password.ps1에서 컴파일하고, 이전 ssh-password.ps1이 askpass 환경을 준비한다. test-password-auth.ps1은 임시 경로와 가짜 자격 증명으로 검사한다.

## 확인 범위

C# 소스를 읽어 정리했다. PowerShell·Python 분석기의 지원 대상은 아니므로 클래스·메서드 시그니처 자동 대조는 수행하지 않았다. 컴파일·실행·실제 자격 증명 조회는 하지 않았다.
