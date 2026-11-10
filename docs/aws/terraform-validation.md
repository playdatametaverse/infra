# Terraform 작성·검증 기록

2026-11-07. 시작 브랜치 `infra;#3`, HEAD `3f9214846f6102ad9d556c700a50a77346ada98a`. 시작 시 이전 가져오기 작업의 83개 파일이 이미 스테이징돼 있었고 unstaged·untracked 변경은 없었다. 기존 변경을 유지한 상태에서 이번 Terraform 변경만 추가했다.

## 변경 범위

- 기존 network·compute·security-rules의 main.tf 3개 수정. 단일 AZ, CPU Standard 강제, 초기 SSH 27, UDP·포트 범위·S3 prefix list 지원.
- 기존 security-groups·peering 모듈 재사용. account 조합 모듈과 data-lake 모듈 추가.
- state-bootstrap, platform, workload-identity, postgresql 실행 루트 분리. 실제 입력 예제와 provider lockfile 포함.
- 자동 확장은 출력 계약만 제공한다. Launch Template·ASG·스케일러·스케줄러를 만들지 않는다.
- Ansible·Python·PowerShell 소스는 수정하거나 추가하지 않았다. 언어별 라우팅 분석기의 적용 대상 변경은 없다.
- 최초 import-manifest.json의 해시는 가져온 당시의 기록이다. 수정한 3개 main.tf가 최초 해시와 다름을 정상 변경으로 구분한다.

## 검사 결과

Terraform CLI 1.17.1 Windows amd64는 공식 배포 ZIP의 SHA256을 확인한 뒤 임시 폴더에서 사용했다. PATH나 사용자 AWS 인증 설정을 변경하지 않았다. AWS provider 6.72.0은 서명 검증된 패키지와 lockfile로 고정했다.

| 검사 | 결과·범위 |
| --- | --- |
| Terraform fmt | 전체 Terraform 소스·테스트 형식 검사 통과 |
| Terraform validate | 실행 루트 4개 및 security-rules 모듈 모두 통과 |
| security-rules mock 테스트 | 3개 통과: TCP/UDP·범위, 잘못된 범위·프로토콜 거부 |
| platform mock 테스트 | 3개 통과: 기본 6대·단일 AZ·NAT 4개·S3 경계·확장 계약, Unlimited/공개 SSH 거부 |
| postgresql mock 테스트 | 3개 통과: 사설 t3.small 3대·Standard·디스크, Unlimited/공개 DB 거부 |
| workload-identity mock 테스트 | 3개 통과: exact subject/audience·운영자 신뢰, wildcard/HTTP 거부 |
| state-bootstrap mock 테스트 | 1개 통과: 공개 차단·자동 비우기 금지·버전 관리·잠금 |
| 합계 | AWS API를 호출하지 않는 mock 테스트 13개 |
| 파일별 문서 | AWS 소스 64개 ↔ 라우팅 문서 64개, 누락·고아 문서 없음 |
| 로컬 Markdown 링크 | 관련 README·AWS·보안·라우팅 문서의 링크 397개 대상 파일 확인, 깨진 링크 없음. 앵커·외부 URL 제외 |

중간 검사에서 security-rules의 서로 다른 입력 객체를 합칠 때 숫자가 문자열로 변환되는 문제를 발견해 명시적 숫자 정규화로 수정했다. 플랫폼 테스트의 list/tuple 비교도 set 비교로 수정한 뒤 통과했다. 실제 AWS IAM 정책 평가나 네트워크 도달성을 mock 결과로 대체하지 않는다.

문서 경로·1:1 대응 검사를 완료했다. 최초 가져온 scale-in.sh의 기존 마지막 빈 줄 경고는 이번 변경에서 고치지 않는다. 실제 계정 입력이 없으므로 실계정 plan·통신·성능 검증 완료로 표시하지 않는다.

## 참조 저장소 대조

- 앱 및 Spark 검토: `playdatametaverse/playdatametaverse` feat/15 `c0d9d3f9436e6fd66658fa3392c94cf3398657ee`. Step2의 tables/checkpoints/state/apps 경로와 Gold 완료 ledger를 IAM 범위에 반영했다. Step1은 MySQL CDC이며 PostgreSQL 전환은 아직 하지 않았다.
- 추가 재사용 후보: `seonghyeonjo2/aws-infra` main `a47b5069e2e89f1256156dc15f605cbb1f0efc78`. VPC 1개·퍼블릭 1개·프라이빗 3개의 다중 AZ 시험 Terraform과 Windows 설치·인증 안내를 검토했다. EC2·NAT·S3·IAM은 해당 시험 Terraform에 없다. 코드 복사·설치 스크립트 실행 없이 인증 안내만 실행 문서에 연결했다.

## 실제 배포 전에 남은 조건

- 계정 ID/profile·VPC CIDR·동일 AZ ID·AMI·SSH 공개키·관리자/홈서버 공인 IP·버킷명·OIDC 도메인 등 실제 값 입력.
- AWS 인증·계정별 한도·기존 네트워크와의 충돌·실제 plan 확인. AWS 자원 생성·변경·삭제는 수행하지 않았다.
- OIDC 공개 discovery/JWKS 준비 뒤 identity 루트 적용, Pod 토큰·S3A 임시 인증 연결과 권한별 실제 성공/거부 시험.
- cloud-init SSH 초기화의 실제 Ubuntu 실행, WireGuard/MTU/Kafka 광고 주소/Pod 연결, 스왑 비활성화와 서비스 설치는 후속 Ansible에서 검증.
- DB 이전용 접속 경로·실제 출발지·데이터 이전·CDC 재개 및 되돌리기 절차 확정.
- 서비스 운영 스케줄, 월~금 종료 후 자원 정리, 실제 비용 재산정은 별도.

Terraform 완료를 사용자에게 보고한 뒤 멈추며, 이번 작업에서 Ansible로 넘어가지 않는다.

## 동작 유지 리팩터링 검증 — 2026-11-07

시작 시 같은 브랜치·HEAD에서 이전 작업의 139개 파일이 스테이징돼 있었고 unstaged·untracked 파일은 없었다. 기존 변경을 유지하며 Terraform 소스 3개와 대응 문서만 갱신했다. 파일 추가·이동·실행 루트 통합은 하지 않았다.

- platform/outputs.tf: 계정 5개의 출력 조립을 공통화했다. 입력·출력 이름과 출력 구조는 유지했다.
- platform/security.tf: 4개 Kubernetes 계정의 VXLAN·kubelet 규칙과 계정별 HTTP/HTTPS 송신 규칙을 공통화했다. 계정별 API·WireGuard 차이, module/resource 주소 및 for_each 키를 유지했다.
- modules/security-rules/main.tf: 정규화된 to_port에 다시 적용하던 coalesce를 제거했다. 검증 조건·오류 메시지·개별 자원 설정은 유지했다.
- 계정별 provider·모듈 5개와 서로 다른 VPC 쌍의 피어링 10개는 필요한 별도 대상이다. 삭제하거나 하나의 자원으로 합치지 않았다. 기존 공개 입력·출력과 미래 확장 출력도 호환성을 위해 유지했다.

기존 mock 테스트에서 입력·provider 선언을 가져와 임시 `.local/refactor/comparison.tftest.hcl`에 assertion 없는 plan 실행 2개를 구성했다. 기본 입력과 별도 포트·관리자/홈서버 CIDR 2개씩·디스크·generation/release를 변경한 입력으로 수정 전후를 비교했다. 이 임시 파일과 JSON 기록은 Git 제외 대상이다. [Terraform mock 공식 설명](https://developer.hashicorp.com/terraform/language/tests/mocking)에 따라 실제 AWS provider 호출을 대체한다.

| 검사 | 결과 |
| --- | --- |
| 기본 입력의 모의 plan | 자원 변경 항목 303개와 루트 출력 5개 일치 |
| 변경 입력의 모의 plan | 자원 변경 항목 308개와 루트 출력 5개 일치 |
| 비교 범위 | 주소순으로 정렬한 resource_changes 전체와 output_changes 전체 JSON 일치. 예정 작업·알려진 값·unknown/sensitive 표식 포함 |
| 기존 검증 | 실행 루트 4개와 security-rules validate 통과, 기존 mock 테스트 총 13개 통과 |
| 형식·문서 | fmt 및 이번 diff 공백 검사 통과. 변경 문서의 로컬 링크 143개와 AWS 소스·문서 64쌍 확인, 누락 없음. 외부 URL·앵커 자동 검사는 제외 |

자원 변경 항목 수는 EC2 수가 아니다. SG 규칙·라우트 등 Terraform 관리 항목을 포함한다. mock plan에서 unknown인 AWS 생성값의 실제 값이나 실제 통신 성능까지 같다고 검증한 것은 아니다. AWS plan/apply·Ansible 실행은 수행하지 않았다.

## 이후 계정 인증·state 연결 확인 — 2026-11-07

위 코드 검증 기록 이후 사용자가 state 버킷을 콘솔의 계정 리전 네임스페이스로 생성하고 로컬 AWS CLI profile을 등록했다. 다음은 별도의 실제 AWS 조회·초기화 결과이며, 앞선 mock 검증과 구분한다.

- AWS CLI 2.39.6에서 account-1~account-5의 STS 계정 ID가 서로 다름을 확인했다. 계정 1은 사용자가 만든 버킷 이름에 포함된 계정과 일치한다. 키는 출력하거나 저장소에 복사하지 않았다.
- state 버킷은 서울, 버전 관리 Enabled, 공개 차단 4개 true, SSE-S3 AES256, BucketOwnerEnforced를 조회했다. IAM의 모든 배포 권한이나 버킷 정책 전체를 검증한 것은 아니다.
- 계정 5개 모두 서울의 기존 VPC 조회 결과가 빈 목록이며 apne2-az1~4를 사용할 수 있었다. 홈서버·VPN·Pod/Service 대역 중복 확인은 아직이다.
- Git 제외 파일인 platform/terraform.tfvars의 계정 ID·profile만 채우고 나머지 미확정 입력은 REPLACE로 유지했다. backend.local.hcl에 실제 state 버킷·account-1 profile·metaverse/platform.tfstate·암호화·use_lockfile을 설정했다.
- platform에서 init -backend-config=backend.local.hcl -input=false가 성공했다. 기존 버킷을 사용하므로 state-bootstrap은 실행하지 않았고 인프라 plan/apply·Ansible도 실행하지 않았다.
- 이후 기존 PC의 id_ed25519.pub를 ssh-keygen으로 확인하고 로컬 tfvars에 반영했다. 개인키 파일의 존재만 확인했으며 개인키 내용은 읽지 않았다.
- 사용자가 공인 IP 7개는 Nginx 웹서비스용, 단일 IP는 SSH 관리용이라고 정정했고 홈서버 WireGuard도 같은 단일 IP로 확정했다. 각 목록을 Git 제외 로컬 입력에 분리해 반영했다.

## 웹 경로·관리·홈서버 허용 범위 갱신 — 2026-11-07

- web_client_cidrs 입력을 추가해 HTTP 80 SG를 명시한 /32별 규칙으로 바꿨다. OIDC용 HTTPS 443 공개는 유지하고, 후속 Nginx에서 OIDC 공개 문서의 정확한 경로만 예외로 두고 서비스 경로를 제한한다. 이는 앞선 동등성 리팩터링 이후 사용자가 요청한 정책 변경이다.
- inventory.nginx_requirements에 서비스 허용 CIDR, OIDC 문서만 공개, 서비스 프록시 전에 제한을 적용할 요구를 추가했다. Ansible 또는 실제 Nginx 설정은 작성·실행하지 않았다.
- platform validate와 변경된 mock 테스트 4개가 통과했다. HTTP 제한·HTTPS 유지·Nginx 전달 정보·SSH/WireGuard 목록 분리를 검사하고 전체 웹 공개 입력 거부를 추가했다. 다른 실행 루트·공통 모듈은 변경하지 않아 이번에는 재실행하지 않았다.
- 실제 IP 목록은 로컬 tfvars에만 저장했다. 실제 인프라 plan/apply는 하지 않았으며 서비스 경로의 허용·거부, TLS 인증서 발급, OIDC 키 조회는 후속 실환경 검증 대상이다.

## platform 로컬 입력 확정 — 2026-11-07

- 사용자가 제안값을 승인하여 Git 제외 terraform.tfvars의 프로젝트 이름·VPC 대역 5개·AZ ID·AMI·데이터 버킷명·generation/release를 채웠다. 기존 계정·공개키·접속 목록과 state backend는 유지했다. 예제 파일에는 실제 값을 복사하지 않았다.
- 실제 AWS 조회에서 다섯 계정 모두 ap-northeast-2a가 apne2-az1이며 available임을 확인했다. Canonical 공개 SSM 경로에서 Ubuntu 24.04 amd64 AMI를 조회하고 EC2 describe-images로 공식 소유자·x86_64·available을 확인했다.
- 로컬 tfvars의 fmt -check와 platform validate가 통과했다. 첫 validate는 격리 환경에서 provider schema 응답 실패로 종료됐으며, 격리 밖에서 같은 구성 검사가 성공했다. validate는 실제 tfvars를 사용하는 plan이나 AWS 배포 권한·버킷 이름 가용성 검증을 대신하지 않는다.
- 플랫폼 로컬 입력에 REPLACE가 남지 않았고 tfvars와 backend.local.hcl이 Git 제외 대상임을 확인했다. Terraform HCL·문서만 변경하여 Python/PowerShell 소스 분석 대상은 없다. 실제 plan·apply·Ansible은 실행하지 않았다.

## 실제 적용 후 상태 확인 및 EIP 교체 계획 수정 — 2026-11-07

사용자가 platform 스크립트에서 APPLY를 실행한 뒤 AWS API를 읽기 전용으로 조회했다. 이전 절의 미배포 기록은 당시 상태이며, 이번 확인에서는 기본 인프라가 생성돼 있다.

- EC2 6대 running, 시스템·인스턴스·연결 EBS 검사 모두 ok. 사양과 서울 a 배치, Standard 크레딧, 루트 20/20/40/50/50/50GiB gp3 암호화 및 delete_on_termination=true를 확인했다.
- NAT 4개·S3 Gateway Endpoint 4개 available, VPC 피어링 10개 active, 조회한 라우팅 테이블의 blackhole 경로 0개. 실제 서버 간 패킷 전달 검사는 수행하지 않았다.
- 데이터·state 버킷 모두 버전 관리 Enabled·공개 차단 4개 true·AES256. 데이터 버킷 정책 IsPublic=false, state 객체 존재를 확인했다. Nginx HTTP 7개 출발지, HTTPS 공개, 배스천 SSH 단일 출발지 등 실제 SG도 확인했다. Nginx 서비스 경로 제한은 후속 Ansible에서 구현해야 한다.
- 첫 실제 재계획은 4 add / 16 change / 4 destroy였다. EIP 연결된 EC2 2대의 associate_public_ip_address가 provider 조회에서 true로 돌아와 코드의 false와 충돌했고, EC2·EIP 연결 교체 및 종속 SG 변경이 계획됐다. 이 계획을 적용하지 않았다.
- compute에서 public_ip=true인 노드만 associate_public_ip_address=null로 생략하고, 사설 노드의 false는 유지했다. 서브넷의 map_public_ip_on_launch=false와 별도 EIP/association 자원은 유지한다. provider 6.72.0의 이 필드는 Optional+Computed이며 조회 시 실제 공인 IP 연결 여부를 읽는다. [provider 소스](https://github.com/hashicorp/terraform-provider-aws/blob/v6.72.0/internal/service/ec2/ec2_instance.go)
- 수정 후 실제 AWS refresh를 포함한 plan -detailed-exitcode는 0, No changes였다. 기록은 Git 제외 platform/.local/post-fix-check.plan.txt에 둔다. 이 수정으로 apply·자원 재생성·state 수동 조작을 하지 않았다. 기존 서버·IP를 유지하며 후속 Ansible 실행 전 단계에서 멈춘다.
- 공통 compute를 사용하는 platform·postgresql validate와 기존 mock 테스트 7개가 통과했고 compute fmt -check를 통과했다. Python/PowerShell 소스는 이번 수정에서 변경하지 않았다. 이전 run-platform.ps1 작업의 전용 분석기 부재는 별도 미해결 사항으로 유지한다.

## SSH 27번 IPv4 수신 복구 — 2026-11-08

- Ansible 사전 점검에서 배스천 SSH 27번 연결이 거절됐다. 기존 개인키는 SSH agent에 정상 등록돼 있었으며, 이번 복구 후 같은 키로 로그인해 인증 문제와 구분했다.
- 사용자 승인으로 배스천에 임시 SSM 전용 IAM 역할·instance profile을 연결하고 배스천 한 대를 재부팅했다. SSM Online 이후 조회한 socket 설정은 `BindIPv6Only=ipv6-only`와 `ListenStream=27`이었다. 실제 수신도 `[::]:27`만 있어 IPv4 접속을 받지 못했다. 재부팅만으로 해결된 문제가 아니다.
- 배스천의 SSH socket drop-in을 `0.0.0.0:27`과 `[::]:27`로 수정하고 daemon-reload·SSH socket/service 재시작을 수행했다. IPv4·IPv6 수신, 기존 키의 ubuntu 로그인, sudo, `sshd -t`, socket 자동 시작을 확인했다. 설정 수정 후 추가 EC2 재부팅은 하지 않았다.
- 공통 compute의 신규 생성용 user_data에도 명시적 IPv4·IPv6 수신을 반영했다. 첫 `sshd -t` 이전 `/run/sshd` 생성도 추가했다. 이 디렉터리 경고는 초기 로그에서 확인한 별도 문제이며 IPv4 연결 거절의 원인과 구분한다.
- 임시 SSH 22번 규칙은 제거했고, 배스천의 SSM profile 연결·profile·역할·정책 연결도 제거했다. API 재조회에서 profile null, 임시 역할·profile 없음, SSH 27번의 기존 관리자 /32 규칙만 존재함을 확인했다. 정리 후에도 기존 키 SSH가 성공했다.
- 배스천에서 Nginx·컨트롤 노드·워커 3대의 사설 IP로 TCP 27번을 점검했으나 모두 연결 거절이었다. 이 5대의 내부 설정 확인·복구는 아직 수행하지 않았으며 같은 원인인지는 별도 검증이 필요하다. 전체 Ansible preflight·edge 배포 완료로 판단하지 않는다.
- compute fmt 검사, platform·postgresql validate 및 기존 mock 테스트 7개가 통과했다. 실제 Terraform plan/apply는 이번 SSH 복구에서 실행하지 않았다. user_data 코드 수정은 이미 생성된 서버 안의 파일을 자동으로 바꾸지 않으며, 후속 plan에서 기존 EC2의 변경·중지/시작 영향을 확인해야 한다.
- 시작 기준은 `infra;#3` 브랜치의 `4961486`이었다. 기존 run-platform.ps1·관련 문서 변경과 docs/ansinle 파일 삭제는 유지했다. 이번 수정에 Python/PowerShell 소스 변경은 없으며, 기존 PowerShell 전용 분석기 부재는 그대로 남아 있다.

## 재생성 검증과 Ansible 인벤토리 갱신 — 2026-11-08

- 사용자가 run-platform.ps1을 적용한 뒤 계정 1의 기존 S3 backend에서 platform state(serial 18)를 읽었다. 계정 1~5의 STS 계정 ID와 실제 EC2 API를 대조했고 6대의 인스턴스 ID·사양·공인/사설 IP가 state와 일치했다.
- EC2 6대 모두 running, 시스템·인스턴스·Attached EBS 상태 검사는 모두 ok다. T3 크레딧은 전부 Standard다. EBS는 20·20·40·50·50·50GiB의 암호화된 gp3이며 모두 in-use다. 계정 2~5 NAT Gateway 4개는 available이다.
- 실제 AWS refresh를 포함한 Terraform 1.17.1의 plan -detailed-exitcode 결과는 0, No changes였다. 이번 점검에서는 apply·삭제·보안그룹 변경을 하지 않았다.
- Git 제외 inventory/hosts.local.yml에서 배스천 ansible_host는 새 공인 IP, 배스천 private_ip와 Nginx·컨트롤·워커 ansible_host는 새 사설 IP로 갱신했다. 기존 사용자·SSH 27·개인키 경로·배스천 ProxyCommand는 유지했다. Kafka 중계 CIDR·포트도 적용된 Terraform 출력과 일치한다. kafka_proxy_host와 Kubernetes API 주소는 해당 인벤토리 값을 참조한다.
- 실제 로컬 인벤토리를 명시해 preflight.yml을 실행했고 6대 모두 ok=4, changed=0, unreachable=0, failed=0이었다. Ubuntu 24.04·Python·sudo 및 배스천 경유 SSH 27 접속을 확인했다. cloud-init status도 모두 done이며 errors와 recoverable_errors가 비어 있었다. cloud-init 조회는 읽기 전용 명령이지만 Ansible ad-hoc command 기본 출력에는 CHANGED로 표시된다.
- 인벤토리 최초 점검 명령에서 WSL 설정 파일 지정이 전달되지 않아 대상 0개로 생략된 실행이 있었다. 성공으로 계산하지 않고 ANSIBLE_CONFIG와 인벤토리 절대경로를 명시해 다시 검사한 위 결과를 근거로 사용한다.
- 원본 state·계정별 API 조회·plan 기록·갱신 전 인벤토리와 해석된 인벤토리는 Git 제외 srcs/aws/ansible/.local/deployment-audit-20261108/에 보관한다. 실제 IP·개인키는 Git에 추가하지 않는다. WireGuard handshake, Kafka listener·중계, 웹 서비스, Kubernetes 설치·Pod 통신·Spark/S3 데이터 처리는 이번 점검에서 실행하지 않았다.

## 승인 기반 워커 확장 준비 — Terraform 1단계, 2026-11-08

- 시작 기준: 전용 worktree의 infra;#6, HEAD d0f8034. 시작 시 tracked/untracked 변경 없음. 다른 worktree의 모니터링·PostgreSQL 변경은 수정하지 않았다.
- 선택 입력 enable_autoscaler(기본 false), 전용 ed25519 공개키를 추가했다. 계정 3·4·5에 Standard t3.medium Launch Template·키페어·전용 IAM 역할, 계정 2 마스터에 역할/profile·AssumeRole 정책, 마스터↔배스천 SSH 27 송수신 규칙을 준비한다. 신규 EC2는 생성하지 않는다.
- 원래 고정 EC2 6대, worker t3.large, VPC/NAT/피어링은 유지한다. 향후 워커 출력만 medium과 전용 키/역할/템플릿 숫자 버전에 맞췄다. 루트 EBS는 encrypted gp3·DeleteOnTermination=true다. 가입 토큰과 SSH 개인키는 Terraform에 넣지 않는다.
- Terraform 1.17.1 / AWS provider 6.72.0에서 backend=false init, validate, fmt -check, AWS provider mock 9개 run(기존 6개 + 활성 구성·공개키 거부·템플릿/IAM 모듈 검사)이 통과했다. 실제 계정 호출·plan·apply·EC2 생성/종료는 하지 않았다. 모의 검증은 실제 IAM 평가 성공이나 서버 동작을 증명하지 않는다.
- 첫 제한 실행 환경에서는 provider schema 응답이 없어 실패했다. 로컬 실행 권한으로 동일 validate/mock test를 다시 실행해 통과한 결과만 위 성공 근거로 기록한다. 독립 모듈의 readonly init은 lockfile 부재로 실패해, 해당 검사를 platform 테스트의 module 실행으로 통합했다.
- 승인·동시 실행 잠금·계정별 추가 1대/전체 3대 제한·80%/3분 판단·20%/5분 축소·15분 생성 보호·drain·신규 노드 가입·metrics-server·Spark Dynamic Allocation은 후속 구현이다. 이번 한도 출력은 정책 입력값이며 IAM이 수량이나 사람 승인을 강제하는 것은 아니다.
- 실제 적용 전 전용 키 준비, 실제 계정 plan과 IAM 권한 평가, 1대 생성→가입→Ready→안전한 정리 검증이 남아 있다. 후속 동적 인스턴스는 platform state 밖에서 생성되므로 platform destroy 전에 먼저 정리해야 한다.
- 관련 README·파일별 라우팅을 갱신하고 AWS 소스 112개에 대응 문서 누락이 없는지 확인했다. 이번 변경은 HCL·Markdown이며 Python/PowerShell 소스 변경은 없다.

## 로컬 Docker 재검증 — 2026-11-08

- 사용자 요청에 따라 WSL Docker 29.9.2에서 hashicorp/terraform:1.17.1(linux_amd64)을 실행했다. 이미지 digest는 sha256:a5d5a5a892c98f60fcbfa81eac2a40fc19e7b3fa7719bccae10ff6111d22524a다.
- Terraform 모듈의 .tf, platform의 .tf/잠금 파일, 합성 .tftest.hcl만 /tmp/metaverse-terraform-test.mNGIZY에 복사했다. AWS 인증정보·실제 tfvars·기존 state는 컨테이너에 전달하지 않았고 backend=false, AWS_EC2_METADATA_DISABLED=true로 실행했다.
- 첫 readonly init 후 Linux provider 캐시 체크섬 오류로 validate/test가 실행되지 않았다. 임시 복사본에서 공식 레지스트리의 서명 검증을 거쳐 init을 실행하니 linux_amd64 h1 체크섬 한 개가 추가됐다. provider 6.72.0과 기존 h1/zh 값은 변하지 않았으며 해당 한 줄만 원본 잠금 파일에 반영했다.
- 최종 컨테이너에서 init -backend=false -input=false -lockfile=readonly, fmt -check -recursive, validate, test를 순서대로 실행해 모두 종료 코드 0이었다. 결과는 9 passed, 0 failed다. 원본 잠금 파일과 검증한 복사본이 줄바꿈을 제외하고 동일함도 확인했다.
- 검증 범위는 기본 6대 유지·확장 준비 활성/비활성·3계정 역할 연결·사설 SSH 경로·Standard medium·암호화 gp3/종료 시 삭제·IAM 정책 조건·잘못된 입력 거부다. 실제 AWS 권한 평가·EC2 생성/가입·부하 기반 증감은 검증하지 않았다.
- 테스트 컨테이너는 --rm으로 제거됐고 기존 Spark 이미지/컨테이너는 변경하지 않았다. 받은 Terraform 이미지와 비밀값 없는 임시 입력 복사본은 남아 있다. 통합 라우팅 색인의 AWS 파일 수 누락도 109→112, 전체 254→257로 정정했다.
