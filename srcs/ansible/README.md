# Kafka 클러스터 Ansible

기존 aws-platform의 Kafka KRaft combined 3노드 역할을 가져왔다. PostgreSQL 역할은 아직 없으며 별도 작성 대상이다. 실제 서버에 설치하거나 설정을 적용하지 않았다.

## 구성과 출처

- `roles/kafka/`: Kafka 설치·설정·스토리지 준비·기동·송수신 검증.
- `roles/java/`: Kafka가 의존하는 Corretto Java 17 설치.
- `roles/pkg/`: Java가 사용하는 패키지 설치와 APT 저장소 등록.
- [kafka.yml](kafka.yml): Kafka만 실행하는 진입점. 3대 전체 실행과 실제 주소 입력을 검사한다.
- [인벤토리 예시](inventory/hosts.example.yml): 대상 Linux 서버 지정.
- [파일별 안내](../../docs/ansinle/kafka-files.md): 가져온 파일과 새 파일의 역할.
- [가져오기 기록](import-manifest.json): 원본 경로·커밋·파일별 SHA256. 역할 13개 파일과 requirements.txt는 원본을 그대로 복사했다.

원본은 `C:/third-project/aws/aws-platform/platform`, 기준 커밋은 `682b5db04d4b235bf0e1ddd201eadcceb2b3b03b`다. AWS의 site.yml, Bastion·프록시·방화벽·MySQL·모니터링 역할, 운영 인벤토리 및 비밀값은 가져오지 않았다.

## 준비 및 검증

컨트롤 노드는 WSL/Linux에서 실행한다. 원본은 Ubuntu 24.04 및 Amazon Linux 2023 변수 파일을 제공한다. 대상은 systemd와 Python 3, 관리자 권한, 패키지·Kafka 다운로드 경로가 준비돼 있어야 한다.

```bash
cd /mnt/c/database/srcs/ansible
# 새 환경을 만들 경우. 기존 Ansible 환경도 사용할 수 있다.
python3 -m venv .venv
. .venv/bin/activate
python -m pip install -r requirements.txt
# /mnt/c 권한에 따른 Ansible 설정 자동 탐색 생략을 피한다.
export ANSIBLE_CONFIG="$PWD/ansible.cfg"
# 아래 두 검사는 원격 서버를 변경하지 않는다.
ansible-inventory -i inventory/hosts.example.yml --graph
ansible-playbook -i inventory/hosts.example.yml kafka.yml --syntax-check
```

실제 대상 지정 시 예시를 `inventory/hosts.local.yml`로 복사하고 세 노드의 `ip`, Linux SSH 사용자·키·포트를 입력한다. 예시의 192.0.2.x는 실제 서버 주소가 아니다. 이름은 kafka-1·kafka-2·kafka-3처럼 서로 다른 숫자로 끝나야 한다. 이 숫자를 node.id로 사용한다.

```bash
# 실제 대상과 권한을 준비한 후 운영자가 실행한다.
ansible kafka -i inventory/hosts.local.yml -m ansible.builtin.ping
ansible-playbook -i inventory/hosts.local.yml kafka.yml --ask-become-pass
```

비밀번호를 인벤토리에 기록하지 않는다. SSH 호스트 키 등록은 별도로 확인한다. Windows SSH를 통한 PowerShell 접속은 Linux Ansible 접속을 대신하지 않는다.

## 가져온 코드의 조건과 한계

- broker 9092, controller 9093. 기본 복제 수 3, 최소 ISR 2, 토픽 자동 생성은 꺼져 있다. 검증도 3노드 전제다.
- `ip` 하나로 실제 bind 주소, advertised.listeners, controller voter 주소를 생성한다. WSL NAT에서 Windows LAN IP와 Linux IP가 다르면 그대로 적용할 수 없다. 수신·광고 주소 분리와 Windows 포트 전달은 아직 구현하지 않았다.
- PLAINTEXT 구성이다. TLS·SASL·ACL은 가져온 코드에 없다.
- 기존 cluster.id를 재사용하고 ID가 서로 다르면 중단한다. 기존 ID를 읽지 못한 노드는 포맷 대상으로 판단하므로 기존 데이터 경로·권한을 적용 전에 확인해야 한다.
- 설정 변경 시 여러 노드가 같은 실행에서 재시작될 수 있다. 무중단 순차 재시작을 구현한 코드는 아니다.
- 검증은 `infra-check` 토픽을 생성·사용·삭제한다. 해당 이름을 업무 토픽으로 사용하지 않는다.
- 방화벽은 별도 준비 대상이다. Kafka 노드 간 9092·9093, 클라이언트에서 각 브로커로 9092 접근이 필요하다.
- 원본 로그는 파일에 누적되며 monitoring 역할의 logrotate를 전제로 한다. 이번 가져오기에는 로그 회전 자동화가 포함되지 않았다.
- 버전·URL·SHA512는 원본 선언을 보존했다. 배포 파일의 현재 다운로드 가능 여부와 실제 클러스터 기동은 별도 검증 대상이다.
