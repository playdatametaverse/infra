# AWS Ansible 실행 안내

[AWS 작업 폴더](../README.md)

기존 재사용 역할·접속 점검에 AWS WireGuard·Nginx 실행 구성을 추가했다. **현재 기본 동작은 EC2 5대의 터널 준비와 HTTP 점검 페이지이며 홈서버·Kubernetes 설치는 하지 않는다.** 실제 inventory·계정 키는 포함하지 않는다. 기존 홈서버 Ansible이나 AWS PostgreSQL 실행 파일에서 이 역할을 호출하도록 변경하지 않았다.

## 가져온 실행 구조

원본은 [이전 프로젝트 platform](https://github.com/encore-ai-campus/mlo-01-p3-team2/tree/82760620ae9c29a55f69aef3fd75f4fd9f4ba059/platform)이다. 기존 역할 18개 파일은 원본과 일치해 다시 복사하지 않았다. [선별·검증 기록](../../../docs/aws/ansible-reuse.md)에 재사용한 부분과 제외한 부분을 기록한다.

| 파일 | 현재 기능 |
| --- | --- |
| [ansible.cfg](ansible.cfg) | 로컬 인벤토리·역할 경로, Python, SSH 연결 재사용 |
| [inventory/hosts.example.yml](inventory/hosts.example.yml) | 배스천 1대 직접 접속, Nginx·컨트롤·워커 3대는 배스천 경유. 목적지와 중계 SSH 모두 27 |
| [preflight.yml](preflight.yml) | 배스천부터 SSH·Python·Ubuntu 24.04·sudo 확인. 실패하면 후속 서버 점검 중단 |

`preflight.yml`은 기존 역할을 호출하지 않고 패키지·SSH·방화벽·클러스터 설정을 바꾸지 않는다. 실제 실행은 SSH 연결과 Ansible 임시 모듈 전송을 수행하며, `--check`도 이 접속 점검을 생략하지 않는다. 최초 접속 키는 OpenSSH `accept-new`로 기록하고, 이미 기록된 호스트 키가 달라지면 연결을 거부한다.

## 접속 준비와 점검

관리 PC의 WSL에서 실행한다. Windows 개인키 경로를 그대로 입력하지 말고 WSL에서 접근 가능한 기존 개인키를 사용하며 권한을 `0600`으로 맞춘다. 배스천에서 개인키를 보관하거나 SSH agent forwarding을 켤 필요는 없다.

1. Ansible을 사용할 WSL 환경을 준비한다. 원본 requirements의 배포용 버전 확정은 아래 제한 사항을 따른다.
2. 이 폴더에서 `cp inventory/hosts.example.yml inventory/hosts.local.yml`을 실행한다. 예제 IP는 접속 대상의 실제 IP가 아니다.
3. Terraform platform에서 `terraform output -json inventory`를 조회하고 아래 대응에 따라 로컬 파일을 채운다. 아직 자동 변환기는 없다.

| Terraform 출력 필드 | 로컬 인벤토리 |
| --- | --- |
| `bastion_public_ip` | `bastion-1.ansible_host` |
| `nodes.bastion.private_ip` | `bastion-1.private_ip` — 워커가 WireGuard로 접속할 사설 주소 |
| `nodes.nginx.private_ip`, `nodes.control.private_ip` | `nginx-1.ansible_host`, `control.ansible_host` |
| `nodes["worker-1"].private_ip` 등 | 해당 워커의 `ansible_host` |
| `ports.ssh` | 공통 `ansible_port` |

인벤토리와 경로를 채운 다음, 이 폴더에서 실행한다. WSL의 `/mnt/c` 경로는 쓰기 권한 때문에 Ansible이 설정 파일 자동 탐색을 생략할 수 있으므로, 신뢰하는 이 저장소의 설정 파일을 명시한다.

```bash
export ANSIBLE_CONFIG="$PWD/ansible.cfg"
ansible-inventory --graph
ansible-playbook preflight.yml --syntax-check
ansible-playbook preflight.yml
```

`--syntax-check`와 `ansible-inventory --graph`는 서버에 접속하지 않는다. 마지막 명령은 실제 접속한다. `hosts.local.yml`은 상위 `.gitignore`에서 제외한다. 비밀번호·WireGuard 개인키를 인벤토리에 넣지 않는다.

## AWS WireGuard·Nginx 실행

[edge.yml](edge.yml)은 Nginx·배스천·워커 3대에 적용한다. 컨트롤 노드에는 WireGuard를 설치하지 않는다. [공통 입력](inventory/group_vars/all/edge.yml)에 합의한 도메인·포트·터널 주소를 두며, 실제 서버 주소는 hosts.local.yml에만 넣는다.

| 대상 | 인터페이스·주소 | 연결 |
| --- | --- | --- |
| Nginx | wg-app / 10.200.0.1 | 홈서버 .199 → 10.200.0.199, .200 → 10.200.0.200을 나중에 연결 |
| 배스천 | wg-data / 10.200.1.1 | 워커 3대와 나중에 Kafka 3대의 중계 |
| 워커 1·2·3 | wg-data / 10.200.1.11·12·13 | 배스천 **사설 IP:51825**로 연결, keepalive 25초 |
| 홈서버 Kafka — 이번 설치 제외 | 10.200.1.201·202·203 예약 | 홈서버에서 배스천 **공인 IP:51825**로 접속 예정 |

```bash
# 이 폴더의 WSL 셸, hosts.local.yml의 실제 값 입력 후:
export ANSIBLE_CONFIG="$PWD/ansible.cfg"
ansible-playbook edge.yml --syntax-check
ansible-playbook edge.yml --list-hosts
ansible-playbook preflight.yml
ansible-playbook edge.yml
ansible-playbook verify-edge.yml
```

- edge.yml은 전체 AWS 피어 공개키를 한 실행에서 교환하므로 `--limit`·부분 태그 실행을 사용하지 않는다. `--check`는 신규 키·서비스 결과를 신뢰할 수 없어 명시적으로 거부한다. 실제 대상에 접속하지 않는 검사는 `--syntax-check`·`--list-hosts`다.
- 각 EC2의 `/etc/wireguard/wg-app.key` 또는 `wg-data.key`를 없을 때만 생성하고 재실행에서 보존한다. 디렉터리 0700, 키·설정 0600이며 로그·diff에 개인키를 출력하지 않는다. 제어 PC 파일·fact cache에도 저장하지 않는다. Ansible 실행 중에는 설정 생성을 위해 개인키를 메모리로 읽는다.
- 기존 pkg 역할은 재사용한다. 기존 common·firewall 역할은 호출하지 않으며 SSH 설정·authorized_keys를 바꾸지 않는다. 전용 `metaverse_wg` nft 테이블만 교체하고 다른 테이블을 비우지 않는다. 기존 방화벽에서 추가 차단이 있으면 접속 점검 실패로 드러나며 자동 해제하지 않는다.
- 워커의 AllowedIPs에는 배스천 터널 주소와 Kafka 터널 주소 3개만 넣는다. 기본 경로·S3 Endpoint·NAT 경로를 바꾸지 않는다. 배스천의 전달은 워커 터널 주소 → Kafka 터널 주소의 TCP 9092와 ICMP로 한정한다. 9092는 홈서버 WSL에 직접 붙인 터널에서 받는 Kafka 리스너 기준이며 Windows 전달용 9097과 구분한다. 실제 Kafka AWS 리스너 포트가 다르면 wg_kafka_ports도 맞춘다.
- IP 전달은 배스천·워커에서 활성화하지만 워커의 Pod 전달은 현재 차단한다. `wg_pod_cidrs`는 예약 입력이며 이 단계에서는 빈 목록만 허용한다. Kubernetes 단계에서 Calico·Pod 경로·출발지 변환·NetworkPolicy를 함께 구현해야 한다. EC2 터널 성공을 Pod 통신 성공으로 판단하지 않는다.
- 서비스 자동 시작을 구성하고 apply 과정에서 워커→배스천 ping을 확인한다. 실제 재부팅은 자동 수행하지 않는다. 사용자가 재부팅한 뒤 verify-edge.yml을 다시 실행해 복구를 확인한다.

### Nginx와 나중에 연결할 항목

도메인은 `bootcampmetaverse.site`, DNS는 가비아이며 DNS 설정·인증서 발급은 후속이다. 현재 `nginx_tls_enabled=false`, `nginx_proxy_enabled=false`이므로 Nginx 공인 IP의 HTTP 80에서 지정된 공인 IP 7개만 점검 페이지를 볼 수 있다. `/healthz`는 EC2 내부 loopback만 접근 가능하다. 클라이언트의 X-Forwarded-For를 신뢰하지 않는다.

전용 ingress EC2의 `/etc/nginx/nginx.conf`를 관리한다. 기존 설정은 변경 시 백업하며 기본 sites-enabled를 포함하지 않는다. 패키지 최초 설치 시 기본 사이트가 잠시 시작되지 않도록 막고, 전체 후보 설정의 nginx -t 통과 후 반영한다. 예제에는 인증서·개인키가 없으며 자체 서명 인증서를 발급하지 않는다.

나중에 DNS와 인증서 파일을 준비하면 nginx_certificate·nginx_certificate_key를 설정하고 nginx_tls_enabled를 켠다. 자동 인증서 발급·갱신은 아직 없다. 프록시는 TLS와 명시적 nginx_routes를 모두 요구하며 HTTPS에서만 켜지고 HTTP는 점검 페이지를 유지한다. route에는 앱의 실제 터널 주소·포트를 넣고, WebSocket·Host·전달 헤더를 함께 설정한다. 광고 .204는 현재 앱 터널 범위에 포함하지 않는다.

홈서버는 직접 키를 생성한 뒤 **공개키만** wg_app_home_peers·wg_kafka_home_peers에 넣어 같은 edge.yml을 재실행한다. 각 항목은 `{address: 터널IP, public_key: 공개키}` 형태다. 홈서버의 AllowedIPs는 앱 쪽은 10.200.0.1/32, Kafka 쪽은 10.200.1.1/32 및 워커 10.200.1.11~13/32를 포함해야 하고 홈서버에서 keepalive를 설정한다. 홈서버 설치·포트·Kafka advertised.listeners 검증은 이 플레이북이 수행하지 않는다. 등록된 홈 피어가 없어도 AWS 단계는 완료할 수 있으며 이를 홈서버 연결 완료로 표시하지 않는다.

OIDC 문서는 아직 공개하지 않는다. Kubernetes의 실제 issuer·공개키가 준비된 뒤 HTTPS의 정확한 문서 경로에만 예외를 추가한다. S3 인증·Kubernetes·Spark·모니터링 설치는 이번 실행에 포함하지 않는다.

[검증 결과와 남은 작업](../../../docs/aws/edge-validation.md)을 확인한다.

## 기존 역할의 적용 전 제한

| 역할 | 현재 동작 | 적용 전 확인 |
| --- | --- | --- |
| common | 패키지·사용자·sudo·SSH 보안 설정·UTC·chrony와 검증 | authorized_keys의 exclusive 적용으로 기존 키를 교체함. sudo 권한과 사용자 입력 재검토 필요 |
| pkg | 미설치 패키지 설치, apt 저장소 등록 보조 tasks | 이미 설치된 패키지의 버전 업그레이드를 보장하지 않음. tasks_from 지정 필요 |
| firewall | nftables input 규칙·부팅 서비스, 연결 확인과 시간 제한 rollback | 원본 역할별 주소 정책이며 Kubernetes·WireGuard·지표 포트 정책 없음 |

common은 Amazon Time Sync 주소 `169.254.169.123` 사용을 검사하므로 그대로 홈서버 WSL에 적용하지 않는다. 배스천 SSH 포워딩 설정은 있으나 Prometheus 터널·재접속 서비스는 없다.

firewall은 SSH `22`를 고정 사용한다. 현재 문서의 AWS SSH `27` 계획과 맞지 않으며, Kubernetes CNI·WireGuard의 forwarding과 UDP 정책도 추가해야 한다. 기존 역할 간 허용은 특정 출발지의 SSH 외 포트를 넓게 허용하므로 새 역할별 최소 포트 정책으로 다시 설계한다. rollback 기능만으로 목표 서버 접속 보존이 검증된 것은 아니다.

`requirements.txt`의 `ansible==14.4.0`은 이전 프로젝트의 선언을 그대로 보존했다. 이 의존성 묶음은 설치·검증하지 않았다. preflight·edge·verify-edge는 임시 ansible-core 2.19.3으로 구문·대상·변수 해석을 검사했다. 현재 edge는 builtin 모듈과 기존 pkg 역할을 사용한다. 이는 기존 common·firewall의 collection 및 배포 환경 전체가 검증되었다는 뜻은 아니다.

기존 역할을 통째로 실행하는 `site.yml`은 없다. 원본 site.yml을 그대로 실행하면 MySQL·MongoDB·ZooKeeper·독립형 Spark까지 배포하므로 가져오지 않았다. preflight 성공은 이 역할들의 적용 준비 완료를 뜻하지 않는다.

Docker·containerd·kubeadm·CNI, Kubernetes의 Spark 배포, exporter·Prometheus 터널은 아직 포함하지 않는다. 기존 Spark YAML을 먼저 확인하며 Spark Operator 사용 여부는 여기서 결정하지 않는다. 홈서버의 WireGuard 적용은 후속 범위다.
