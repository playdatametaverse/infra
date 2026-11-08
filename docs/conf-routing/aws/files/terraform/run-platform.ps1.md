# terraform/run-platform.ps1

[소스](../../../../../srcs/aws/terraform/run-platform.ps1) · [AWS 목록](../../README.md)

platform 전용 PowerShell 실행 진입점이다. 스크립트 위치를 기준으로 stacks/platform을 찾고 입력 파일 존재와 REPLACE 잔여 여부를 검사한다. 기존 state backend로 init → validate → plan → show를 실행한다. 단계별 종료 코드가 0이 아니면 중단하고 원래 작업 디렉터리로 복귀한다.

- 입력: `TerraformPath`는 실행 파일 경로다. 생략하면 PATH의 terraform을 찾고, 없으면 LOCALAPPDATA 아래 기존 임시 Terraform 1.17.1 경로를 사용한다. 도구를 다운로드하지 않는다.
- 입력: `PlanOnly`는 계획 확인까지만 실행하고 확인 질문과 apply를 생략한다.
- 함수: `Invoke-PlatformTerraform`은 `Arguments`를 전달하고 종료 코드를 검사한다.
- 선언 조건: 입력 검사를 통과하면 실행한다. PlanOnly가 없고 사용자가 대문자 APPLY를 입력한 경우에만 저장한 계획을 적용하고 output을 실행한다.
- 참조 관계: platform의 terraform.tfvars·backend.local.hcl을 사용한다. 실행마다 고유한 reviewed-<GUID>.tfplan을 저장하며 Git 제외 규칙을 따른다. 선택적 DB·OIDC·Ansible을 호출하지 않는다.
- 검증 범위: 지정된 sync-powershell.ps1 분석기가 없어 그 분석기의 7개 항목·문서 대조는 수행하지 못했다. 기본 PowerShell AST 구문 검사와 수동 코드·문서 대조를 사용한다. 실제 AWS 생성은 실행하지 않았다.
