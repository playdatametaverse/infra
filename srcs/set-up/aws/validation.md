# 독립 AWS PostgreSQL 검증 기록

2026-11-08 초기 코드 작성 시의 검증 기록이다. 기본 AWS platform이 이미 올라간 뒤 추가 배포하는 구성이다. 아래 초기 검증 이후 사용자가 실제 배포를 진행했으며 후속 런타임 수정 검증은 마지막 절에 구분한다.

| 검사 | 결과 |
| --- | --- |
| Terraform 1.17.1 init -backend=false / validate | AWS provider 6.72.0, 통과. 실제 S3 backend 연결이나 AWS plan/apply가 아님 |
| Terraform mock test | 2개 통과. 계정별 2+1, t3.small Standard, 공인 IP 없음, 데이터 볼륨·인벤토리·프록시 /32 범위 및 잘못된 서브넷 거부 확인 |
| Ansible site.yml / verify.yml --syntax-check | ansible-core 2.21.0에서 통과 |
| Ansible 로컬 계약 | DB 3대와 배스천 모의 호스트 실패 0. 역할 validate/prepare·AWS 포트·200 연결 상한·데이터 경로·HBA·슬롯 훅·loopback HAProxy·Squid ACL 대조 |
| 프록시 환경 상속 | play 환경과 task 고유 environment를 함께 사용해도 http(s)_proxy·no_proxy가 남는 것을 실제 로컬 명령으로 확인 |
| HAProxy 3.2.26 -c | DB 3대의 렌더링된 설정 모두 통과 |
| Squid | 삭제되는 Ubuntu 24.04 컨테이너의 squid -k parse로 렌더링된 설정 통과. 실제 배스천 기동·다운로드 시험은 아님 |
| Bash | 두 실행 스크립트 bash -n 통과 |

AWS 조회 시 계정 1·2 서울 리전의 서브넷 목록이 비어 있었다. 사용자가 이 작업은 기본 platform이 실행 중이라는 가정으로 준비하도록 확인했다. 따라서 기존 VPC/state와 연결한 실제 plan, EC2 SSH, EBS 포맷·마운트·재부팅 복구, 새 PostgreSQL 복제·HAProxy SQL, 실제 다운로드 프록시는 아직 검증하지 않았다. 현재 홈서버의 실행 검증 결과를 새 AWS 클러스터의 검증으로 간주하지 않는다.

재실행할 로컬 검증:

~~~powershell
terraform -chdir=terraform init -backend=false
terraform -chdir=terraform validate
terraform -chdir=terraform test
~~~

~~~bash
cd ansible
export ANSIBLE_CONFIG="$PWD/ansible.cfg"
ansible-playbook -i inventory/hosts.example.yml site.yml --syntax-check
ansible-playbook -i inventory/hosts.example.yml verify.yml --syntax-check
ansible-playbook -i inventory/hosts.example.yml tests/contracts.yml -e ansible_connection=local
bash -n ../run-ansible.sh ../run-terraform.sh
~~~

모의 주소는 실제 배포에 쓰지 않는다. 테스트는 로컬 .local/에 렌더링 파일만 기록하며 원격 서버를 수정하지 않는다. 운영 실행 전 실제 인벤토리·새 DB 비밀번호·SSH 키/호스트 키·서브넷 대역 여유를 확인한다.

## 2026-11-08 Patroni 재실행 오류 수정 검증

사용자 배포 후 DB 3대를 읽기 전용으로 점검했다. Python 3.13.18, Patroni 4.1.5, pip check는 정상이었지만 관리 기록의 requirements SHA256과 실제 prefix/requirements.txt가 달랐다. py_consul-1.8.0.dist-info/RECORD에서 해당 파일의 소유를 확인했으며 실제 내용은 requests>=2.0 한 줄, SHA256은 a6f8fb9f29b5bddf7f5f4192f076e6af65d178a917aa0305c14fd53e447e6dbc였다.

- site.yml·verify.yml Ansible 구문 검사 통과.
- 실제 install.yml의 상태 판정식·보호 assert를 사용한 로컬 10개 사례 통과: 알려진 충돌, 정상 이전 파일, 패키지 불일치, pip check 실패, 알 수 없는 파일, 이전 파일 링크, 새 정상 파일, 새 파일 변조, 이전 후 파일 삭제, 잘못된 기록 경로. 예상 거부 7건을 rescue로 검증했고 최종 failed=0, changed=0이다.
- 수정된 install.yml을 inspect_only로 DB 3대에서 실행: 각 ok=21, changed=0, failed=0. 전체 고정 패키지와 관리 기록이 일치하고 3대 모두 migration_eligible=true임을 확인했다.
- 위 읽기 전용 검사에서는 원격 파일 복구·패키지 설치·서비스 재시작을 실행하지 않았다. 이후 사용자가 수정한 코드로 apply 및 별도 verify를 실행했고 아래 로그를 제공했다.

## 사용자 제공 실제 배포·검증 결과

2026-11-08 사용자 실행 로그 기준으로 apply가 성공했다. 배스천은 ok=15, changed=0이며 DB 1/2/3은 각각 ok=431/415/415, changed=12다. 모든 대상에서 unreachable=0, failed=0이었다.

별도 verify 결과는 DB 1/2/3 각각 ok=143/138/138, changed=0, unreachable=0, failed=0이다. HAProxy 3대의 5000·5001 수신 및 각 프록시를 통한 실제 SQL 읽기·쓰기 역할 검사가 통과했다. 이는 실제 배포 당시 사용자가 제공한 실행 결과이며 현재 AWS 자원 존재 여부를 다시 조회한 결과는 아니다.

시험 데이터를 넣고 apply 재실행 전후 내용을 비교하는 보존 시험, 실제 장애 전환·재부팅 복구·앱 및 Kafka 연결은 별도 후속 검증이다. 자원 삭제 명령은 안내했으나 삭제 완료 여부는 이 기록에서 확인하지 않았다.
