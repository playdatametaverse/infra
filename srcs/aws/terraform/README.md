# AWS Terraform 실행 구성

[AWS 작업 폴더](../README.md) · [확정 구성](../../../docs/aws/README.md) · [검증 기록](../../../docs/aws/terraform-validation.md)

기존 network·compute·security-groups·security-rules·peering 모듈을 재사용한다. 사용자가 platform을 적용한 뒤 실제 AWS 상태를 조회했다. EIP 연결 후 Nginx·배스천의 불필요한 교체 계획을 발생시키던 공인 IP 설정을 수정하고 실제 재계획의 No changes를 확인했다. **Ansible·서비스 배포와 서버 간 통신 검증은 아직이다.**

## 실행 루트

| 폴더 | 담당 자원 | 실행 시점 |
| --- | --- | --- |
| [state-bootstrap](stacks/state-bootstrap/main.tf) | 계정 1의 전용 state S3 버킷, 암호화·공개 차단·버전 관리 | Terraform으로 버킷을 준비할 때만. 현재는 콘솔 생성으로 생략 |
| [platform](stacks/platform/main.tf) | 계정 5개의 VPC·피어링 10개·기본 EC2 6대·NAT 4개·S3 Endpoint 4개·데이터 버킷·IAM 정책 | 기본 인프라 |
| [workload-identity](stacks/workload-identity/main.tf) | 계정 1의 OIDC provider, 작업별 IAM 역할, PC 배포 역할 | 공개 HTTPS discovery/JWKS 준비 후 |
| [postgresql](stacks/postgresql/main.tf) | 계정 2 기존 사설 서브넷의 PostgreSQL용 t3.small 3대·전용 데이터 EBS·보안그룹 | DB 이전이 필요할 때만 |

각 루트는 별도 state key를 사용한다. platform은 PostgreSQL 루트를 호출하지 않는다. DB 루트는 VPC·NAT·피어링을 다시 만들지 않고 platform 출력값을 입력받는다. DB를 사용 중일 때 platform의 네트워크를 먼저 제거하지 않는다.

분리 기준은 계정 수가 아니라 **실행 시점과 관리할 자원**이다. state-bootstrap은 다른 구성이 state를 저장할 버킷을 먼저 준비한다. platform은 다섯 계정을 한 번에 구성한다. workload-identity는 후속 Nginx 설정으로 공개 HTTPS 인증 문서가 준비되어야 적용할 수 있어 분리했다. postgresql은 요청한 대로 DB 이전이 필요할 때만 실행한다. 네 루트를 반드시 한 번에 적용하는 구조가 아니다.

platform 안의 main.tf·accounts.tf·peering.tf·security.tf·providers.tf·variables.tf·outputs.tf는 읽기 편하도록 주제별로 나눈 것이다. 같은 폴더의 .tf 파일은 하나의 구성으로 함께 읽히며 파일마다 따로 apply하지 않는다. 파일명 순서가 실행 순서도 아니다. 이 파일들은 합칠 수 있지만 실행 횟수나 state 수가 줄어들지는 않는다. modules는 실행 루트가 호출하는 재사용 코드다.

## 확정값과 입력값

배치·사양·디스크·네트워크의 기준은 [AWS 구성](../../../docs/aws/README.md)이다. 코드의 기본값은 그 구성에 맞췄으며 CPU 크레딧은 Standard만 허용한다. 다음은 실제 배포 전에 채워야 할 값이다.

- 실제 계정 ID·CLI profile·겹치지 않는 VPC /16 대역·AZ ID·Ubuntu 24.04 x86_64 AMI·SSH 공개키·관리자/홈서버 공인 CIDR·버킷명·generation/release는 사용자 입력이다.
- OIDC 도메인·Kubernetes namespace·기존 PC 운영자 IAM principal은 실제 인증 구성 전에 확인한다. 비밀 액세스 키·SSH 개인키·WireGuard 개인키·kubeadm 가입 토큰은 tfvars에 넣지 않는다.

각 루트의 terraform.tfvars.example은 미확정 값을 REPLACE 표시로 남겼다. 그대로 배포하는 입력이 아니다. terraform.tfvars로 복사해 실제 값을 채운다. 실제 tfvars·state·plan·로컬 backend 설정은 Git에서 제외한다.

## 로컬 도구와 인증

Terraform >=1.11,<2.0, AWS provider ~>6.68을 사용한다. 검증 환경은 Terraform 1.17.1 / provider 6.72.0 / Windows amd64이며 lockfile을 포함한다. AWS CLI 인증은 실제 계정별 profile에 준비하고 provider의 allowed_account_ids로 다른 계정 적용을 차단한다.

참고 검토: [seonghyeonjo2/aws-infra Windows 설치·인증 안내](https://github.com/seonghyeonjo2/aws-infra/blob/a47b5069e2e89f1256156dc15f605cbb1f0efc78/scripts/setup-windows/README.md). 그 저장소의 Terraform 최소 1.6 조건은 이 프로젝트 조건과 다르며 설치 스크립트를 복사하거나 실행하지 않았다. 다중 AZ 테스트 네트워크도 가져오지 않았다.

## 코드 검사

각 루트에서 다음 명령으로 검사한다. backend=false 초기화와 validate는 실제 계정·리소스 연결 성공을 검증하지 않는다.

~~~powershell
terraform init -backend=false -input=false
terraform fmt -check -recursive
terraform validate
terraform test
~~~

테스트는 모든 AWS provider를 mock으로 대체한다. 테스트 파일의 apply는 모의 리소스 평가이며 실제 AWS apply가 아니다. security-rules 모듈도 자체 테스트를 갖는다. 실제 AWS 인증을 이용한 plan과 네트워크 시험은 별도다.

## state 준비 및 기본 실행

Windows에서는 [run-platform.ps1](run-platform.ps1) 하나로 기본 인프라의 init → validate → plan → show를 실행한다. 계획을 확인하고 대문자 APPLY를 입력하면 해당 계획으로 apply → output을 실행한다. 오류가 발생하면 중단한다. 실행 위치와 무관하게 스크립트 옆 stacks/platform을 사용하며 실제 입력에 REPLACE가 남으면 중단한다.

~~~powershell
& "C:\database\srcs\aws\terraform\run-platform.ps1"
# 계획 확인까지만 실행:
& "C:\database\srcs\aws\terraform\run-platform.ps1" -PlanOnly
~~~

Terraform 실행 파일은 PATH에서 찾고, 없으면 LOCALAPPDATA 아래 기존 임시 1.17.1 경로를 사용한다. 다른 설치 위치는 -TerraformPath로 지정한다. 실행별 고유한 reviewed-<GUID>.tfplan을 생성해 확인 대기 중인 다른 계획과 섞이지 않게 한다. 이 스크립트는 platform만 실행하며 PostgreSQL·OIDC·Ansible은 별도 단계다.

**현재 선택한 경로는 콘솔에서 state 버킷 생성 → platform에서 기존 버킷 사용이다.** 계정 리전 네임스페이스의 최종 버킷 이름을 backend.local.hcl에 넣고 계정 1 profile로 init을 완료했다. state-bootstrap은 실행하지 않으며 그 루트의 state 이전도 필요 없다. 기존 버킷을 state-bootstrap으로 다시 생성하려고 하지 않는다. 실제 값은 Git에서 제외한 로컬 파일에만 둔다.

platform의 Git 제외 terraform.tfvars에는 합의한 프로젝트 이름·계정 ID·profile·VPC 대역·AZ ID·공식 Ubuntu AMI·기존 PC의 ED25519 공개키·접속 허용 목록·데이터 버킷명·generation/release를 모두 채웠다. 계정 5개의 서울 a 영역이 동일한 AZ ID임을 조회했다. state 버킷은 기존 backend 설정을 유지하고 데이터 버킷은 별도로 생성했다. generation은 데이터·checkpoint·상태 경로, release는 배포 코드 경로를 구분하며 후속 Spark 설정과 일치시켜야 한다. 사용자의 apply 이후 상태 조회와 변경 없는 재계획까지 확인했다. 실제 통신·애플리케이션 권한 검증은 후속 단계다.

접속 목록은 admin_cidrs(배스천 SSH), web_client_cidrs(웹서비스), home_public_cidrs(홈서버 WireGuard)로 구분한다. 웹서비스의 공인 IP 7개와 관리·홈서버용 단일 공인 IP는 서로 섞지 않는다. HTTP 80은 SG에서 web_client_cidrs만 허용한다. HTTPS 443은 OIDC 문서 접근을 위해 SG에서 공개하며, 실제 웹서비스 IP 제한은 후속 Nginx에서 적용한다. inventory.nginx_requirements는 허용 목록과 서비스 프록시를 열기 전에 제한을 적용해야 한다는 요구를 전달한다. 이 출력만으로 Nginx 접근 제한이 설치되는 것은 아니다.

아래 1~3번은 **향후 state 버킷도 Terraform으로 생성하기로 선택했을 때의 대안 절차**다.

1. state-bootstrap의 예제를 채우고 init → plan → 변경 목록 검토 → apply 순서로 전용 state 버킷을 준비한다. 최초 bootstrap state는 로컬에 생성되므로 보존한다.
2. 생성한 backend 출력값으로 각 루트 안에 backend.local.hcl을 작성한다. profile은 state 버킷을 소유한 계정 1의 인증이다. provider용 계정 2~5 profile과 구분한다.
3. bootstrap에도 아래의 backend 선언을 backend.local.tf로 추가한 뒤 init -migrate-state로 로컬 state를 이전한다. 빈 새 state로 시작하거나 기존 state를 삭제하지 않는다.

backend.local.tf의 내용:

~~~hcl
terraform {
  backend "s3" {}
}
~~~

backend.local.hcl 예시(REPLACE를 실제 값으로 교체):

~~~hcl
bucket       = "REPLACE_STATE_BUCKET"
key          = "REPLACE_PROJECT/platform.tfstate"
region       = "ap-northeast-2"
profile      = "REPLACE_ACCOUNT_1_PROFILE"
encrypt      = true
use_lockfile = true
~~~

key는 각각 state-bootstrap.tfstate, platform.tfstate, workload-identity.tfstate, postgresql.tfstate로 분리한다. bootstrap 이전 명령:

~~~powershell
terraform init -migrate-state -backend-config=backend.local.hcl
~~~

platform 등 처음 실행하는 나머지 루트:

~~~powershell
terraform init -backend-config=backend.local.hcl
terraform plan -var-file=terraform.tfvars -out=reviewed.tfplan
terraform show reviewed.tfplan
terraform apply reviewed.tfplan
terraform output -json
~~~

plan 파일에는 구성 정보가 들어 있으므로 Git에 넣지 않는다. 계정 인증·할당량·AMI·CIDR 충돌·기존 자원과의 관계는 실제 plan 전에 확인한다. 기존 프로젝트 state나 자원을 자동 인수하지 않는다.

## S3 접근 범위

기준 소스는 playdatametaverse의 feat/15 커밋 c0d9d3f9436e6fd66658fa3392c94cf3398657ee, Step2 Settings 및 jobs.py다. pipeline 접두어 아래 tables/<generation>, checkpoints/<generation>, state/<generation>을 구분한다.

| 역할 | 읽기 | 쓰기·운영상 삭제 |
| --- | --- | --- |
| Bronze | 실행 코드, 자기 출력·상태 | bronze 테이블·자기 checkpoint·bronze-identity |
| Silver | 실행 코드·bronze·자기 출력·상태 | silver·error 테이블·자기 checkpoint·silver-identity |
| Gold | 실행 코드·silver·자기 출력·상태 | gold 테이블·자기 checkpoint·gold-identity·gold-batches |
| 탐색 앱 | bronze·silver·gold, 완료 ledger | 없음 |
| PC 배포 역할 | 해당 release 코드 | apps/<release> 업로드만, 삭제 없음 |

Writer의 DeleteObject는 자기 경로의 checkpoint 정리·임시 객체 처리용이며 다른 작업 경로나 객체 버전 삭제 권한은 없다. 버전 관리 때문에 삭제 마커·과거 버전의 저장 비용이 남을 수 있다. 데이터·checkpoint 수명 주기는 자동으로 지정하지 않았다.

Nginx·배스천·마스터·워커 EC2 자체에 S3 데이터 역할을 붙이지 않는다. 서비스·이동·광고·포인트·Kafka에도 데이터 버킷 권한을 주지 않는다. Spark Driver와 Executor 및 탐색 Pod가 별도 서비스 계정의 OIDC 임시 권한을 사용한다. PC 역할은 명시한 기존 IAM 사용자/역할만 신뢰하며, PC의 기존 인증 주체에도 필요한 AssumeRole 권한이 있어야 한다.

workload-identity는 Nginx의 공개 HTTPS discovery/JWKS 문서가 준비된 뒤 적용한다. 자체 kubeadm에서는 IAM 역할이나 서비스 계정 annotation만으로 인증 연결이 완성되지 않는다. 후속 작업에서 projected token, audience, AWS_ROLE_ARN, AWS_WEB_IDENTITY_TOKEN_FILE과 Driver·Executor 양쪽의 AWS SDK/S3A 임시 인증 provider를 연결해야 한다. 원본 앱의 고정 액세스 키 provider와 RustFS 전용 제한도 아직 수정하지 않았다.

## Terraform과 Ansible의 경계

Terraform은 EC2·네트워크·디스크·SG·IAM·S3와 초기 SSH 수신 포트만 구성한다. cloud-init은 Ubuntu용 SSH 27과 노드 메타데이터를 기록한다. 설치·포맷·DB 초기화·WireGuard·kubeadm·CNI·Spark·모니터링을 실행하지 않는다.

후속 Ansible 요구사항:

- Kubernetes 마스터·워커의 스왑을 끄고 재부팅 후에도 유지. kubelet failSwapOn=true, 읽기 전용 kubelet 포트 비활성화.
- Calico는 VXLAN 전용으로 구성하고 BGP를 비활성화한다. VXLAN 4794/UDP, API 6448/TCP, 보안 kubelet 10255/TCP 등 Terraform 출력값과 실제 수신 설정을 일치시킨다. 별도 Typha나 다른 CNI 기능을 추가할 경우 필요한 SG 규칙도 따로 검토한다.
- Nginx ↔ 홈서버 .199/.200 앱용 터널, 배스천 ↔ 홈서버 Kafka .201/.202/.203 데이터용 터널을 구성한다. 워커에는 WireGuard를 설치하지 않고 배스천 사설 Nginx TCP 중계로 접속한다. 각 Kafka 노드에 WireGuard를 설치하며 .199/.200을 Kafka 통로로 쓰지 않는다.
- kafka_proxy_ports는 브로커 201/202/203을 각각 TCP 19092/19093/19094에 대응시킨다. 워커 사설 서브넷만 배스천 중계로 접근한다. inventory.kafka_proxy의 주소·포트·allowed_cidrs를 Ansible과 맞춘다. 홈서버 AWS listener는 9094이고 advertised.listeners는 해당 배스천 사설 IP:중계 포트여야 한다. 기존 LAN 9092·Windows 9097은 유지한다.
- WireGuard 키·주소·라우팅·MTU·호스트 방화벽·Pod 출발지·Kafka advertised.listeners를 실제로 검증한다. SG의 UDP 허용만으로 터널이 설치되는 것은 아니다.
- OIDC 공개키 게시와 Pod 임시 인증, PostgreSQL CDC 전환, 실제 S3 읽기·쓰기 검증을 수행한다.
- Nginx HTTPS에서는 issuer의 discovery 문서와 jwks_uri에 지정된 공개키 JSON의 정확한 경로만 공개한다. 서비스·API·WebSocket에는 web_client_cidrs 허용 후 나머지 거부를 적용하고, 기본 가상 호스트·직접 IP 접근도 우회 경로가 되지 않게 한다. 해당 공개 경로로 앱 요청을 프록시하거나 디렉터리 전체를 공개하지 않는다. 허용/거부 시험을 마친 뒤 서비스 프록시를 연다. HTTP 80도 7개 IP로 제한하므로 인증서 발급 때 공개 HTTP-01 접근을 가정하지 않는다.
- Terraform 완료 보고 후 Ansible로 넘어간다. 이후 Prometheus·Grafana, 마지막에 Jenkins 순서다. 당장은 PC에서 배포한다.

배스천 프록시를 필수 출구로 사용하지 않는다. 계정 2~5에는 NAT 1개씩, S3 Gateway Endpoint 1개씩을 둔다. S3 Endpoint 정책은 데이터 버킷으로 제한한다. 다른 S3 버킷에 의존하는 이미지 저장소를 채택할 경우 별도 허용 범위를 검토한다. 인터넷 TCP 80/443은 다운로드·STS·인증용으로 허용한다.

## 자동 확장 준비 — Terraform 1단계

platform의 future_worker_inputs는 계정 3~5의 subnet·SG·AMI·사양·키 이름·API·kafka_bootstrap_servers·wireguard_required=false·Standard·스왑 금지 요구를 제공한다. 추가 워커도 이 사설 서브넷과 worker SG를 사용한다. CNI/관리/Kafka 중계 SG는 워커 서브넷을 기준으로 허용하여 고정 노드 IP 변경에 종속되지 않는다.

고정 노드는 Capacity=fixed / ManagedBy=terraform, 확장 노드는 Capacity=dynamic / ManagedBy=autoscaler로 구분한다. 선택 입력으로 계정 3·4·5의 Launch Template·전용 SSH 공개키·IAM 역할, 계정 2 마스터의 instance profile, 마스터 → 배스천 SSH 27 규칙을 준비한다. 실제 추가 EC2·ASG·스케일러 프로세스는 생성하지 않는다.

```hcl
enable_autoscaler = true
autoscaler_ssh_public_key = "ssh-ed25519 실제_전용_공개키 autoscaler-controller"
```

기본값은 false이므로 기존 tfvars에는 추가 권한이나 관리 경로를 적용하지 않는다. 위 공개키는 별도로 준비한 마스터 실행용 키의 공개 부분이며 개인키는 입력하지 않는다. 마스터의 개인키 배치와 배스천 authorized_keys 등록은 후속 Ansible에서 처리한다. 이번 단계만으로 새 워커 SSH·Kubernetes 가입이 완료되는 것은 아니다.

템플릿은 t3.medium·Standard·기존 worker 사설 서브넷/SG·공인 IP 없음·암호화 gp3 루트 디스크(기본 50GiB)·종료 시 루트 삭제를 사용한다. AMI의 실제 root_device_name을 조회한다. 초기화는 기존과 같은 IPv4/IPv6 SSH 27 준비까지이며 join 토큰이나 애플리케이션 키를 포함하지 않는다.

`terraform output -json autoscaler`는 계정별 역할 ARN·템플릿 ID·숫자 버전·태그·추가 한도 1대, 전체 추가 한도 3대와 고정 워커 ID를 제공한다. `future_worker_inputs`의 추가 워커 사양도 t3.medium으로 맞췄으며 기존 기본 워커 t3.large는 유지한다. 후속 실행기는 숫자 템플릿 버전을 사용하고 실행 인자로 사양·크레딧·디스크·네트워크·user-data를 덮어쓰지 않아야 한다.

마스터 역할은 계정 3·4·5 전용 역할의 AssumeRole만 허용한다. 각 역할은 지정 템플릿/리소스로 t3.medium을 생성하고, Project·Account·Role·Capacity·ManagedBy 태그가 모두 일치하는 추가 워커만 종료할 수 있다. 기존 인스턴스 태그 변경·IAM PassRole·Launch Template 수정 권한은 주지 않는다. [AWS Launch Template 권한 예제](https://docs.aws.amazon.com/AWSEC2/latest/UserGuide/ExamplePolicies_EC2.html#iam-example-launch-templates)를 기준으로 작성했으며 실제 API 권한 검증은 후속 단계다.

**한도·사용자 승인·사용률 판단·안전한 drain은 IAM이나 템플릿으로 보장되지 않는다.** 아직 스케일러·신규 워커 Ansible·metrics-server·Spark Dynamic Allocation은 구현하지 않았다. 이 준비만 적용하고 생성 API를 수동 반복 호출하는 방식으로 운영하지 않는다. 후속 구현에서 생성 중인 EC2까지 세고 승인·중복 방지 → 생성 → Ansible → 신규 노드 Ready 확인 → 승인·drain 성공 → 종료를 연결한다.

확장 워커는 향후 스케일러가 만들므로 platform Terraform state의 EC2 목록에 들어가지 않는다. **platform destroy 전에 추가 워커를 모두 정리하고 EC2·루트 EBS 제거를 확인해야 한다.** 아직 자동 정리 스크립트는 없으며 네트워크를 먼저 삭제하지 않는다. 템플릿을 삭제하는 것만으로 해당 템플릿에서 만든 EC2가 삭제되지는 않는다.

Standard에서 CPU 크레딧이 소진되면 사용률 기반 확장 판단도 영향을 받는다. 후속 스케일러는 CPU 임계값만이 아니라 Pending Pod·작업 적체·크레딧 상태를 함께 검토해야 한다.

## 선택적 DB와 정리

PostgreSQL 루트의 client_cidrs는 앱 HAProxy·CDC가 실제로 사용하는 출발지다. 홈서버 DB 이전 경로와 변환 후 주소를 확정하기 전에는 임의 대역으로 채우지 않는다. 데이터 이전·슬롯/CDC 재개·접속 대상 변경·되돌리기는 이 Terraform이 수행하지 않는다. 단일 AZ의 DB 3대는 AZ 장애 대비 구성이 아니다.

DB 데이터 EBS와 state 버킷은 prevent_destroy로 보호한다. 데이터 버킷은 force_destroy=false다. 종료일 정리는 보존할 데이터와 state를 먼저 결정하고 보호 자원별 절차를 마련한다. EC2 시작·중지 스케줄과 자동 자원 삭제는 이번 Terraform에 없다. NAT·EBS·공인 IP 등의 과금은 EC2 중지만으로 모두 종료되지 않는다.
