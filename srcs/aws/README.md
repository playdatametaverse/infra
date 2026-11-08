# AWS 인프라 작업 폴더

이 폴더는 AWS 소스의 진입점이다. **구성을 이해하려면 [AWS 구성](../../docs/aws/README.md), 입력과 실행 방법을 보려면 [Terraform 실행 안내](terraform/README.md)**를 읽는다. 2026-11-08 삭제 후 기본 인프라를 재생성했고 실제 상태·Terraform No changes를 확인했다. 새 IP를 Ansible 로컬 인벤토리에 반영해 6대 모두 SSH 사전 점검을 통과했다. WireGuard·Nginx·Kubernetes 코드와 검증 진입점은 준비했으며 실제 서비스 배포는 아직이다.

| 위치 | 내용 | 상태 |
| --- | --- | --- |
| [spark](spark/README.md) | 기존 Spark 코드용 AWS YAML, Operator 설정, 수동 키 등록·S3 코드 업로드 안내 | 로컬 검증용 템플릿. 이미지 digest·Kafka 입력 미정, 실제 배포 전 |
| [terraform](terraform/README.md) | 기본 인프라·state·OIDC 역할·선택 DB의 독립 실행 구성 | 기본 인프라 배포·재계획 확인. OIDC·선택 DB는 후속 |
| [ansible](ansible/README.md) | 배스천 경유 점검, Nginx·배스천 WireGuard와 Kafka TCP 중계, kubeadm 마스터 1대·워커 3대 구성 | 로컬 검사 및 재생성 EC2 6대 SSH 사전 점검 통과. 실제 서비스 설치·홈서버 연결·Spark는 후속 |
| [references/node-auto-scaler](references/node-auto-scaler/README.md) | 이전 확장·축소 참고 코드 | 실행 연결 안 함, 후속 작업 |
| [import-manifest.json](import-manifest.json) | 최초 가져온 31개 파일의 출처·해시 | 역사적 가져오기 기준 |

파일별 설명은 [AWS 라우팅](../../docs/conf-routing/aws/README.md), 검사 근거는 [Terraform 검증](../../docs/aws/terraform-validation.md), 최초 출처·해시는 [가져오기 검증](../../docs/aws/import-validation.md)에서 확인한다. 이 자료들을 배포할 때마다 순서대로 읽을 필요는 없다. 이전 state·인증 키·AWS 자원은 자동으로 가져오지 않는다.

기본 EC2 6대의 CPU·RAM·파일시스템·디스크 IO는 [monitoring.yml](ansible/monitoring.yml)로 준비한다. run-ansible.sh가 설치·검증을 호출하며 실제 EC2 적용 및 .206 HTTPS 수집 연결은 아직이다.
