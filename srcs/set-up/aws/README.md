# AWS PostgreSQL 추가 구축

기본 AWS platform이 이미 실행 중일 때 쓰는 독립 작업 폴더다. 기존 VPC·피어링·사설 라우팅 테이블·배스천을 재사용한다. 홈서버 .201/.202/.203의 PostgreSQL은 변경하지 않으며 데이터를 이전하거나 기존 클러스터에 가입하지 않는다.

## 구성

| 항목 | 내용 |
| --- | --- |
| 계정 1 | PostgreSQL EC2 2대, DB 서브넷 10.81.20.0/24 |
| 계정 2 | PostgreSQL EC2 1대, DB 서브넷 10.82.20.0/24 |
| EC2 | 모두 Ubuntu 24.04 amd64, t3.small, Standard 크레딧, 공인 IP 없음 |
| 디스크 | 노드별 암호화 gp3 루트 20GiB·PostgreSQL 데이터 50GiB |
| AZ | apne2-az1 단일 AZ. 계정 분리는 AZ 장애 분산이 아님 |
| state | 기존 계정 1 S3 버킷의 별도 metaverse/standalone-postgresql.tfstate |
| 관리 | 운영자 → 기존 배스천 SSH 27 → DB SSH 27 |
| 다운로드 | DB 3대 → 배스천 사설 IP:3128 Squid → 공개 HTTP/HTTPS 저장소 |

Terraform은 DB 서브넷 2개·기존 라우팅 테이블 연결·EC2 3대·데이터 EBS 3개·SG 2개·계정별 키페어와 필요한 보안 규칙을 만든다. VPC·피어링·NAT·EIP·S3 버킷·배스천 인스턴스는 만들지 않는다. 배스천의 기존 SG에는 DB /32별 프록시 수신 및 SSH 송신 규칙만 추가한다. 현재 플랫폼의 배스천 SG가 하나라는 조건을 검사한다. 두 VPC의 기존 피어링 경로가 VPC 전체 대역을 포함해야 한다.

Ansible은 배스천에 별도 metaverse-db-proxy 서비스를 설치하고, DB 데이터 EBS를 /srv/postgresql에 마운트한 뒤 PostgreSQL·Patroni·etcd·HAProxy를 구축·검증한다. 기존 Nginx·WireGuard 설정은 수정하지 않는다. 이미 실행 중인 별도 Squid나 미관리 TCP 3128 리스너가 있으면 중단한다. 패키지 기본 squid.service는 비활성·마스킹하여 재부팅 시 전체 인터페이스에 열리지 않게 한다.

## 홈서버에서 가져온 부분

roles/postgresql·patroni·etcd·haproxy와 구축/검증 playbook을 이 폴더 안에 복사했다. 원본 경로·SHA256은 import-manifest.json에 기록했다. 실행 시 srcs/ansible이나 srcs/aws 소스 디렉터리를 참조하지 않는다. 원본을 수정해도 이 복사본은 자동 갱신되지 않는다.

- PostgreSQL 18.6, Patroni 4.1.5, etcd 3.7.3, HAProxy 3.2.26 및 Patroni 전용 Python 의존성.
- 실제 홈서버와 맞춘 max_connections=200, shared_buffers=128MB, work_mem=4MB, maintenance_work_mem=64MB.
- 동기 quorum 1대, strict=false. 동기 대상이 없을 때 비동기로 전환할 수 있다.
- 슬롯 동기화 서비스·콜백·종료 훅, HAProxy 7d timeout·keepalive·장애 감지 정책.
- AWS 클러스터 이름은 aws-standalone-postgresql로 분리한다. 홈서버 비밀번호는 복사하지 않는다.
- Windows 포트 프록시가 없으므로 EC2가 5437·8013·2384·2385에서 직접 수신한다. 복제 허용 출발지는 EC2 3대 /32로 교체하고 홈서버의 samenet 허용 규칙은 가져오지 않는다.
- HAProxy는 홈서버와 같이 각 DB의 loopback 5000/5001, 통계 7000을 사용한다. 현재 외부 앱 접속 경로가 아니다.
- 2GiB t3.small에서 연결 상한 200이 동시 부하 200건을 처리한다는 뜻은 아니다. 같은 설정을 재현한 시작값이며 실제 앱 풀·부하 검증이 필요하다. HAProxy 빌드는 메모리를 고려해 1개 작업으로 제한한다.

## 실행

기본 platform을 먼저 실행하고 최신 state가 S3에 저장되어 있어야 한다. 해당 state의 inventory 및 account_links 출력을 읽으므로 기본 구성이 삭제됐거나 출력이 없으면 이 작업을 진행할 수 없다. 기본 platform 삭제 전에 이 추가 구성을 먼저 정리해야 한다.

PowerShell에서 최초 입력 파일 준비:

~~~powershell
Set-Location C:\database\srcs\set-up\aws\terraform
Copy-Item backend.hcl.example backend.local.hcl
Copy-Item terraform.tfvars.example terraform.tfvars
~~~

terraform.tfvars의 ami_id를 확인하고 public_key에 기존 EC2 접속 키의 **공개키**를 넣는다. 개인키·DB 비밀번호는 Terraform 입력에 넣지 않는다. 예제 값은 자동으로 현재 값을 조회하거나 확정하지 않는다.

같은 폴더에서 Terraform을 직접 사용할 수 있다:

~~~powershell
terraform init -backend-config=backend.local.hcl
terraform validate
terraform plan -out=reviewed.tfplan
terraform show reviewed.tfplan
terraform apply reviewed.tfplan
~~~

명령어의 terraform이 PATH에 없으면 기존 실행 파일의 전체 경로로 바꾼다. 위 apply는 실제 추가 자원을 만든다. apply 전에 생성·변경·삭제 목록을 확인한다. backend의 key는 기본 platform이나 기존 optional PostgreSQL과 공유하지 않는다.

WSL에서 순서를 묶어 실행하려면:

~~~bash
cd /mnt/c/database/srcs/set-up/aws
# Linux Terraform이 없다면 현재 PC의 실제 terraform.exe 경로를 지정한다.
export TF_BIN=/mnt/c/Users/Playdata/AppData/Local/Temp/codex-terraform-1.17.1/terraform.exe
bash run-terraform.sh plan
bash run-terraform.sh apply
# PowerShell에서 이미 apply했다면 아래만 실행하여 IP와 EBS ID를 전달한다.
bash run-terraform.sh inventory
~~~

apply가 성공해야 새 인벤토리를 기록한다. 기존 hosts.local.yml을 삭제하고 시작하지 않는다. 생성된 파일은 Git 제외다. TF_BIN 경로는 PC마다 다를 수 있다.

Ansible은 WSL/Linux에서 실행한다. 기존 Ansible 환경을 쓰거나 venv에 ansible/requirements.txt를 설치한다. SSH 호스트 키는 인벤토리의 새 주소를 AWS 콘솔 등 신뢰 가능한 경로로 대조한 뒤 등록한다. 스크립트는 호스트 키 검증을 끄지 않는다.

~~~bash
cd /mnt/c/database/srcs/set-up/aws
eval "$(ssh-agent -s)"
ssh-add ~/.ssh/metaverse_aws_ed25519
cp ansible/inventory/secrets.example.yml ansible/inventory/secrets.local.yml
chmod 600 ansible/inventory/secrets.local.yml
# 편집기로 서로 다른 새 관리자/복제 비밀번호를 입력한다.
# 기존 venv를 사용한다면 ANSIBLE_PLAYBOOK에 그 ansible-playbook 경로를 지정한다.
bash run-ansible.sh apply
bash run-ansible.sh verify
~~~

Vault 암호화 파일을 쓰면 각 실행 끝에 --ask-vault-pass를 붙인다. apply는 데이터 디스크 준비 → DB 구축 → 검증까지 실행한다. verify는 기존 공유 조회 검증만 수행하며 설치·재시작하지 않는다. 새 설치 후 Pending reboot가 있더라도 이 실행기가 자동 재부팅하지 않는다.

### Patroni 의존성 파일 충돌 수정

Patroni 고정 의존성 목록은 패키지 prefix 밖의 `/opt/patroni-runtime.requirements.txt`에 저장한다. `py-consul 1.8.0`이 `/opt/patroni-runtime/requirements.txt`에 자기 의존성 파일을 설치하므로 두 파일을 분리한다. 설치 완료를 기록하기 전에 고정 목록의 SHA256도 다시 확인한다.

기존 배포는 관리 기록의 식별값·ready 상태, Python·모든 고정 패키지 버전·드라이버 import·pip check가 일치하고, 새 파일이 없으며 이전 파일이 정상 고정 목록 또는 확인된 py-consul 파일 해시인 경우에만 경로를 이전한다. 사전 검사는 이전 가능 여부만 확인하고 파일을 쓰지 않는다. 실제 apply에서 새 파일·해시를 확인한 뒤 관리 기록에 requirements_path를 추가하며 DB·패키지·서비스는 이 복구 작업으로 변경하지 않는다. 기존 새 파일의 변조나 이전 완료 후 파일 삭제는 자동 복구하지 않고 중단한다. 재실행은 위 run-ansible.sh apply 명령을 사용한다.

### 데이터 보존

NVMe 장치 번호 대신 Terraform 데이터 EBS의 볼륨 ID로 장치를 찾는다. 다른 볼륨·파티션·다른 마운트 지점·미관리 파일시스템·서명이 있으면 중단한다. 확인된 빈 디스크만 ext4로 생성하고 UUID로 fstab에 등록한다. Patroni에는 RequiresMountsFor=/srv/postgresql을 추가해 재부팅 시 루트 디스크에 잘못 쓰지 않게 한다.

데이터 EBS의 prevent_destroy=true를 원본대로 유지했다. 따라서 bash run-terraform.sh destroy-plan은 보호된 데이터 볼륨 때문에 거부되는 것이 정상이다. **데이터까지 폐기하기로 결정했을 때만** 이 독립 폴더 terraform/modules/compute/main.tf의 데이터 EBS prevent_destroy를 false로 바꾸고, terraform plan -destroy 결과를 검토한 뒤 적용한다. 기본 srcs/aws 코드를 변경할 필요는 없다. 이 코드에는 자동 데이터 삭제·복원·다른 볼륨 채택 기능이 없다.

Terraform 삭제는 배스천에 설치한 Ansible 파일을 지우지 않는다. DB를 모두 삭제한 뒤 전용 프록시가 필요 없다면 배스천의 metaverse-db-proxy 서비스만 중지·비활성화하고 해당 unit과 /etc/squid/metaverse-db.conf를 정리한다. 기존 Nginx·WireGuard나 다른 서비스는 유지한다. 인스턴스를 중지해도 EBS 등의 요금은 남는다.

## 홈서버 연결은 다음 단계

연결 목표는 움직임(.199)·서비스(.200)·Kafka 쪽 Connect/CDC → AWS DB, 광고(.204) → 게임 서버의 DB 중계 → AWS DB다. 이번 사용자 확정 범위는 Terraform·PostgreSQL까지이므로 Tailscale, 앱 접속 SG/HBA, 게임 서버 중계는 구성하지 않는다. 이 코드만 실행하고 앱에서 즉시 접속할 수 있다고 판단하면 안 된다.

ads/metaverse DB·앱 계정·테이블·publication·논리 슬롯·커넥터·데이터 이전도 별도다. 홈서버에서 확인한 슬롯 이름은 동기화 정책이며 DB나 슬롯을 생성하지 않는다. 외부 앱을 붙일 때는 Tailscale 정책·실제 수신 출발지·DB 인증·Primary 탐색 경로를 함께 맞춘다.

## 검증과 파일 지도

Terraform validate 및 mock 테스트, Ansible syntax-check·로컬 역할/템플릿 계약 검사, HAProxy 구문 검사와 Squid 컨테이너 구문 검사는 실제 AWS 배포와 구분한다. 구체적인 결과는 [검증 기록](validation.md), 코드별 설명은 [라우팅 목록](../../../docs/conf-routing/set-up/aws/README.md)에 둔다.

공식 참고: [EBS NVMe 볼륨 식별](https://docs.aws.amazon.com/ebs/latest/userguide/identify-nvme-ebs-device.html), [Squid 접근 제어](https://www.squid-cache.org/Doc/config/http_access/), [Ansible 환경변수](https://docs.ansible.com/projects/ansible-core/stable-2.22/playbook_guide/playbooks_environment.html).
