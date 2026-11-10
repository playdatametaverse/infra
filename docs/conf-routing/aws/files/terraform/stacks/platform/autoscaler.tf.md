# terraform/stacks/platform/autoscaler.tf

[소스](../../../../../../../srcs/aws/terraform/stacks/platform/autoscaler.tf) · [AWS 목록](../../../../README.md)

enable_autoscaler=false일 때 추가 자원은 없다. true이면 마스터 IAM 역할/profile/AssumeRole 정책과 계정 3·4·5의 autoscaler-worker 모듈 3개, 마스터 → 배스천 SSH 송수신 규칙 두 개를 준비한다. 각 규칙의 상대 주소는 실제 사설 IP /32다. 워커 직접 SSH 경로를 추가하지 않는다.

autoscaler 출력은 활성 여부·서울 리전·컨트롤 EC2 ID·배스천 사설 IP·SSH 포트·기본 워커 ID·전체 추가 한도 3·계정별 템플릿 설정이다. 출력의 한도는 후속 실행기용 계약이며 Terraform이 실행 중인 추가 EC2 개수를 검사하지는 않는다. 신규 EC2·ASG·스케일러 서비스·Kubernetes 가입은 생성하지 않는다.

IAM 역할 연결은 accounts.tf → account 모듈 → compute의 기존 instance_profiles 입력을 통해 마스터 한 대에만 적용한다. 후속 Ansible이 전용 개인키와 배스천 인증을 준비해야 실제 관리 접속이 가능하다. 플랫폼 삭제 전 동적 워커 정리가 필요하다.
