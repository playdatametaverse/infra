# terraform/README.md

[소스](../../../../../srcs/aws/terraform/README.md) · [AWS 목록](../../README.md)

실행 루트 네 개의 분리 이유, 같은 폴더의 .tf 파일을 함께 실행한다는 점, 실제 입력·명령·S3 권한·OIDC 적용 순서·자동 확장 연결 지점과 검증 한계를 안내한다. 배치·사양은 AWS 구성 문서를 기준으로 링크한다.

현재는 콘솔에서 만든 state 버킷을 platform backend에 연결한다. state-bootstrap 실행·state 이전은 생략하고, Terraform으로 새 state 버킷을 생성하는 절차는 대안으로 구분한다. 실제 ID·버킷명·profile은 Git 제외 로컬 설정에 둔다.

platform 로컬 입력의 미확정 값을 합의한 값으로 채웠으며 state·데이터 버킷의 구분과 generation/release의 경로 의미를 안내한다. 사용자의 apply 이후 AWS 상태 확인과 EIP 교체 계획 수정 후 No changes를 기록한다. 실제 서비스 통신 완료를 뜻하지 않는다.

run-platform.ps1의 통합 실행과 PlanOnly 사용법을 안내한다. 기본 실행도 계획 표시 후 APPLY 입력이 있어야 실제 적용하며, TerraformPath로 도구 경로를 지정할 수 있다.

웹·SSH·WireGuard 출발지 분리와, OIDC 문서만 공개하고 서비스 경로를 제한하는 후속 Nginx 요구사항을 설명한다.

[Terraform 검증 기록](../../../../aws/terraform-validation.md)을 따른다. 실제 AWS 적용·Ansible 실행·통신 성공을 증명하는 문서가 아니다.

Kafka AWS 경로는 워커 사설 TCP → 배스천 Nginx stream → WireGuard → 홈서버 TCP 9094다. 워커 터널은 제거하고 배스천의 브로커별 19092·19093·19094를 사용한다. 최신 실행 조건과 검증 한계는 소스 README를 따른다.


자동 확장 준비 절에 선택 활성화 입력, 전용 공개키, Standard medium 템플릿, 계정 간 IAM, 출력 계약, 아직 구현하지 않은 승인·한도·가입·축소와 동적 워커 선행 정리 절차를 설명한다.
