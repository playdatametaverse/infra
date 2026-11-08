# AWS Ansible 실행 안내

[AWS 작업 폴더](../README.md)

기존 재사용 역할·접속 점검에 AWS WireGuard·Nginx와 Kubernetes 실행 구성을 추가했다. **edge.yml은 Nginx·배스천의 터널, 배스천 Kafka TCP 중계, 웹 점검 페이지와 기존 워커 터널 정리를 담당한다. kubernetes.yml은 마스터 1대·워커 3대를 설치한다.** 홈서버·Spark·S3 OIDC는 별도 후속 작업이다. 실제 inventory·개인키는 포함하지 않는다. 기존 홈서버 Ansible이나 AWS PostgreSQL·HAProxy 실행 파일은 변경하지 않는다.

2026-11-08 사용자 재생성 후 Terraform state와 실제 EC2 API를 대조해 **hosts.local.yml을 새 IP로 갱신**했다. 6대 모두 배스천 경유 SSH 27·Python·Ubuntu 24.04·sudo 사전 점검과 cloud-init 완료를 확인했다. 이후 Kubernetes 배포가 진행됐고, readOnlyPort 생략을 처리하도록 검증 코드를 보완해 실제 4노드 Ready·기본 구성·DNS·6방향 워커 간 Service 통신을 확인했다. [실행 결과와 남은 범위](../../../docs/aws/kubernetes-validation.md)를 따른다. 다음에 자원을 다시 생성하면 인벤토리도 다시 갱신하며 이전 IP·호스트 키를 그대로 신뢰하지 않는다.

## 한 번에 실행

새 EC2 IP를 inventory/hosts.local.yml에 반영한 뒤 WSL의 어느 폴더에서든 실행한다.

```bash
bash /mnt/c/database/srcs/aws/ansible/run-ansible.sh
```

[run-ansible.sh](run-ansible.sh)는 폴더 이동과 ANSIBLE_CONFIG 지정을 한 뒤 기존 `$HOME/.cache/aws-ansible-import-check/bin/ansible-playbook`으로 edge.yml → verify-edge.yml → monitoring.yml → verify-monitoring.yml → kubernetes.yml → verify-kubernetes.yml을 실행한다. 오류가 나면 그 자리에서 멈추며 Terraform 실행이나 인벤토리 자동 갱신은 하지 않는다. 실행 인자는 없다.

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
| `nodes.bastion.private_ip` | `bastion-1.private_ip` — 워커가 Kafka TCP 중계로 접속할 사설 주소 |
| `nodes.nginx.private_ip`, `nodes.control.private_ip` | `nginx-1.ansible_host`, `control.ansible_host` |
| `nodes["worker-1"].private_ip` 등 | 해당 워커의 `ansible_host` |
| `ports.ssh` | 공통 `ansible_port` |
| `kafka_proxy.allowed_cidrs`, `kafka_proxy.ports` | group_vars/all/edge.yml의 `kafka_proxy_allowed_cidrs`, `kafka_proxy_brokers[].port`와 일치시킴 |

`inventory.kafka_proxy.bootstrap_servers`는 이후 Spark의 Kafka 접속 주소다. `kafka_wireguard_endpoint`는 홈서버 Kafka의 WireGuard endpoint와 배스천 터널 주소다. 인벤토리·공통 변수는 아직 자동 갱신되지 않는다.

인벤토리와 경로를 채운 다음, 이 폴더에서 실행한다. WSL의 `/mnt/c` 경로는 쓰기 권한 때문에 Ansible이 설정 파일 자동 탐색을 생략할 수 있으므로, 신뢰하는 이 저장소의 설정 파일을 명시한다.

```bash
export ANSIBLE_CONFIG="$PWD/ansible.cfg"
ansible-inventory --graph
ansible-playbook preflight.yml --syntax-check
ansible-playbook preflight.yml
```

`--syntax-check`와 `ansible-inventory --graph`는 서버에 접속하지 않는다. 마지막 명령은 실제 접속한다. `hosts.local.yml`은 상위 `.gitignore`에서 제외한다. 비밀번호·WireGuard 개인키를 인벤토리에 넣지 않는다.

## AWS WireGuard·Nginx 실행

[edge.yml](edge.yml)은 Nginx·배스천·워커 3대 전체를 대상으로 실행한다. 워커는 이전에 이 프로젝트가 만든 터널 설정을 정리하며 새 WireGuard를 설치하지 않는다. 컨트롤 노드도 WireGuard 설치 대상이 아니다. [공통 입력](inventory/group_vars/all/edge.yml)에 도메인·포트·터널 주소를 두며, 실제 서버 주소는 hosts.local.yml에 넣는다.

| 대상 | 인터페이스·주소 | 연결 |
| --- | --- | --- |
| Nginx | wg-app / 10.200.0.1 | 홈서버 .199 → 10.200.0.199, .200 → 10.200.0.200을 나중에 연결 |
| 배스천 | wg-data / 10.200.1.1 | 사설 TCP 19092·19093·19094 → Nginx stream → Kafka 터널 TCP 9094 |
| 워커 1·2·3 | WireGuard 없음 | VPC 피어링을 통해 배스천 **사설 IP:19092·19093·19094**로 연결 |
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

- edge.yml은 기존 워커 정리와 Nginx·배스천 설정을 함께 실행하므로 `--limit`·부분 태그 실행을 사용하지 않는다. `--check`는 명시적으로 거부한다. 실제 대상에 접속하지 않는 검사는 `--syntax-check`·`--list-hosts`다.
- Nginx·배스천의 `/etc/wireguard/wg-app.key` 또는 `wg-data.key`를 없을 때만 생성하고 재실행에서 보존한다. 디렉터리 0700, 키·설정 0600이며 로그·diff에 개인키를 출력하지 않는다. 제어 PC 파일·fact cache에도 저장하지 않는다. Ansible 실행 중에는 설정 생성을 위해 개인키를 메모리로 읽는다.
- 기존 pkg 역할은 재사용한다. 기존 common·firewall 역할은 호출하지 않으며 SSH 설정·authorized_keys를 바꾸지 않는다. 전용 `metaverse_wg` nft 테이블만 교체하고 다른 테이블을 비우지 않는다. 기존 방화벽에서 추가 차단이 있으면 접속 점검 실패로 드러나며 자동 해제하지 않는다.
- 배스천은 Nginx stream으로 TCP 연결을 받아 별도 Kafka 연결을 만든다. 워커 서브넷만 허용하고 공인 IP에는 중계 포트를 바인딩하지 않는다. 19092 → 10.200.1.201:9094, 19093 → .202:9094, 19094 → .203:9094를 고정 대응시키며 임의 브로커로 부하 분산하지 않는다. 홈서버가 보는 출발지는 `proxy_bind`로 고정한 10.200.1.1이다.
- 배스천의 wg-data 출력은 Kafka 주소 3개의 TCP 9094와 ICMP만 허용하고 터널 forwarding은 차단한다. Kafka 트래픽을 IP 라우터나 SSH 터널로 전달하지 않으므로 배스천의 IP forwarding을 새로 켜지 않는다. 기본 경로·S3 Endpoint·NAT 경로는 유지한다.
- 이전 워커의 프로젝트 표시가 있는 wg-data.conf, 전용 nft 테이블·서비스·sysctl 파일만 정리한다. 개인키·패키지·다른 방화벽 규칙은 보존한다. Kubernetes가 사용할 커널 IP forwarding 값을 0으로 바꾸지 않는다. 식별되지 않은 기존 wg-data.conf는 자동 삭제하지 않고 실패한다.
- 서비스 자동 시작과 워커 → 배스천 TCP 수신을 검사한다. 이 TCP 연결 성공만으로 홈서버 연결이나 Kafka 소비 성공을 판단하지 않는다. 실제 재부팅은 자동 수행하지 않으며 재부팅 후 verify-edge.yml을 다시 실행한다.

### Kafka 홈서버 연결 조건

AWS만 먼저 적용할 수 있다. 홈서버 3대에는 별도로 WireGuard와 **AWS용 Kafka listener TCP 9094**를 준비한다. 기존 LAN listener 9092와 Windows 전달 9097, 브로커 간 통신은 유지한다. AWS listener의 advertised.listeners는 각각 **배스천 사설 IP:19092 / :19093 / :19094**여야 한다. Spark는 bootstrap 접속 뒤 Kafka가 알려 준 주소에도 접속하므로, 기존 LAN 주소를 광고하면 초기 접속 후 실패한다.

홈서버 wg-data 방화벽은 **10.200.1.1 → 자기 터널 IP의 TCP 9094**와 필요한 ICMP만 허용하며 DB·Patroni·etcd 접근을 허용하지 않는다. 이 저장소의 AWS 실행은 홈서버 listener·방화벽을 변경하지 않는다. 홈서버 연결 뒤 다음 검사를 켠다.

```bash
ansible-playbook verify-edge.yml -e kafka_verify_home=true
# Kubernetes 설치 후: 워커별 Pod × 브로커 3대의 Kafka 프로토콜 응답 검사
ansible-playbook verify-kubernetes.yml -e kafka_verify_home=true
```

기본값 `kafka_verify_home=false`는 홈서버 검사를 생략한다. 첫 명령은 배스천 → 홈서버 TCP 연결, 두 번째는 9개 Pod 경로의 Kafka ApiVersions 응답을 확인한다. Kafka Metadata의 광고 주소와 실제 Spark 소비·체크포인트·S3 저장은 별도 검증해야 한다.

### Nginx와 나중에 연결할 항목

도메인은 `bootcampmetaverse.site`이며 DNS 레코드·인증서 준비는 후속이다. 현재 `nginx_tls_enabled=false`, `nginx_proxy_enabled=false`이므로 Nginx 공인 IP의 HTTP 80에서 지정된 공인 IP 7개만 점검 페이지를 볼 수 있다. `/healthz`는 EC2 내부 loopback만 접근 가능하다. 클라이언트의 X-Forwarded-For를 신뢰하지 않는다.

전용 ingress EC2의 `/etc/nginx/nginx.conf`를 관리한다. 기존 설정은 변경 시 백업하며 기본 sites-enabled를 포함하지 않는다. 패키지 최초 설치 시 기본 사이트가 잠시 시작되지 않도록 막고, 전체 후보 설정의 nginx -t 통과 후 반영한다. 예제에는 인증서·개인키가 없으며 자체 서명 인증서를 발급하지 않는다.

나중에 DNS와 인증서 파일을 준비하면 nginx_certificate·nginx_certificate_key를 설정하고 nginx_tls_enabled를 켠다. 자동 인증서 발급·갱신은 아직 없다. 프록시는 TLS와 명시적 nginx_routes를 모두 요구하며 HTTPS에서만 켜지고 HTTP는 점검 페이지를 유지한다. route에는 앱의 실제 터널 주소·포트를 넣고, WebSocket·Host·전달 헤더를 함께 설정한다. 광고 .204는 현재 앱 터널 범위에 포함하지 않는다.

2026-11-08 사용자가 제공한 앱 .199·.200과 Kafka .201·.202·.203의 공개키를 공통 입력에 등록했다. Nginx에는 앱 피어 2개, 배스천에는 Kafka 피어 3개가 렌더링되며 광고 .204는 제외한다. 파일 등록만 수행했으며 AWS 적용·홈서버 터널 연결은 아직 검증하지 않았다.

홈서버는 직접 키를 생성한 뒤 **공개키만** wg_app_home_peers·wg_kafka_home_peers에 등록한다. 각 항목은 `{address: 터널IP, public_key: 공개키}` 형태다. 홈서버의 AllowedIPs는 앱 쪽 10.200.0.1/32, Kafka 쪽 10.200.1.1/32만 포함하고 홈서버에서 keepalive를 설정한다. Kafka 피어 3개의 공개키 등록은 필수지만 홈서버가 아직 연결되지 않아도 AWS 설정은 가능하다. 홈서버 설정·advertised.listeners 적용은 이 플레이북이 수행하지 않는다.

OIDC 문서는 아직 공개하지 않는다. Kubernetes의 실제 issuer·공개키가 준비된 뒤 HTTPS의 정확한 문서 경로에만 예외를 추가한다. S3 인증·Kubernetes·Spark·모니터링 설치는 edge.yml 실행에 포함하지 않는다.

[검증 결과와 남은 작업](../../../docs/aws/edge-validation.md)을 확인한다.

## Kubernetes 설치와 검증

`kubernetes.yml`은 기존 preflight → 노드 준비(containerd·스왑·커널·패키지) → 마스터 Docker 설치 → kubeadm init → 워커 join → Calico VXLAN 순서다. 마스터는 기본 NoSchedule taint를 유지하고 admin.conf를 서버 안에만 둔다. HAProxy·홈서버 PostgreSQL은 호출하지 않는다. 마스터 1대이므로 컨트롤 플레인 HA 구성은 아니다.

입력은 [kubernetes.yml 변수](inventory/group_vars/all/kubernetes.yml)에 모았다. Kubernetes 1.35.9 / 패키지 1.35.9-1.1, cri-tools 1.35.0-1.1, containerd.io 2.4.2-3~ubuntu.24.04~noble, Calico v3.33.0과 매니페스트 SHA256을 고정했다. CRI 검사에 쓰는 crictl은 cri-tools를 명시적으로 설치하고 hold한다. Ubuntu 24.04 amd64 전용이며 버전 변경은 별도 검토가 필요한 업그레이드다.

- Pod 10.244.0.0/16, Service 10.96.0.0/12, DNS 10.96.0.10. VPC·홈서버·WireGuard 대역 중복과 노드 사설 IP를 설치 전에 검사한다. 다른 LAN/VPN 대역을 추가하면 k8s_other_cidrs에도 반영한다.
- API 6448, 인증되는 kubelet API 10255, VXLAN UDP 4794. kubelet readOnlyPort=0, 익명 인증 비활성이다. 마스터 내부 etcd 2379/2380, scheduler 10259, controller-manager 10257은 기본값이며 kube-proxy 상태 포트는 127.0.0.1:10256이다. 내부 포트를 인터넷이나 VPC 전체에 새로 개방하지 않는다.
- containerd와 kubelet에 systemd cgroup을 사용한다. fstab swap을 주석 처리하고 전체 systemd unit-file 목록에서 .swap 유닛만 골라 mask하며 활성 swap을 끈다. 스왑 유닛이 없으면 해당 처리를 생략하고 실제 목록 조회 오류는 실패시킨다. kubelet failSwapOn=true를 유지한다. 재부팅은 실행하지 않는다.
- Calico는 VPC InternalIP를 사용하고 VXLAN Always, BGP/IPIP 비활성, MTU 1380, iptables NFT backend로 구성한다. kube-proxy는 iptables 모드다. Pod에서 배스천으로 나갈 때 Calico natOutgoing이 출발지를 워커 사설 IP로 바꾸므로 SG와 Nginx가 워커 서브넷을 허용한다. WireGuard 전용 Pod SNAT은 사용하지 않는다. 기존 방화벽 규칙 전체를 비우지 않는다.
- `/etc/kubernetes/metaverse-install.json`에 초기 입력을 보존한다. 다른 클러스터·버전·주소·대역 변경은 거부하고 자동 reset·데이터 삭제를 하지 않는다. admin.conf/kubelet.conf가 있으면 init/join을 생략한다. 중간 실패로 일부 파일만 생긴 경우에는 원인을 확인하고 수동 복구해야 하며 재실행만으로 모든 부분 실패를 복구한다고 보장하지 않는다.
- 워커별 가입 토큰은 15분 만료로 생성하며 no_log로 처리한다. join 결과와 무관하게 임시 파일을 제거하고 토큰을 폐기한다. 재실행에서 기존 인증서·가입 키를 다시 만들지 않는다.
- 현재 기본 4노드 전체 실행만 지원한다. `--limit`, `--check`로 설치 일부만 실행하지 않는다. 미래 자동 확장에서는 worker 역할을 재사용할 수 있지만 이 진입점의 3워커 검증·인벤토리도 함께 확장해야 한다. 추가 워커의 WireGuard 키·피어 등록은 필요하지 않다.

아래 명령은 **재생성된 EC2의 실제 인벤토리로 WSL에서** 실행한다. 설치는 실제 서버를 변경하며 지금 로컬 검증에서는 실행하지 않았다.

```bash
cd /mnt/c/database/srcs/aws/ansible
export ANSIBLE_CONFIG="$PWD/ansible.cfg"
ansible-playbook kubernetes.yml --syntax-check
ansible-playbook verify-kubernetes.yml --syntax-check
ansible-playbook preflight.yml
ansible-playbook edge.yml
ansible-playbook verify-edge.yml
ansible-playbook kubernetes.yml
ansible-playbook verify-kubernetes.yml
```

verify-kubernetes.yml은 서비스·스왑·kubelet 설정·노드 4대 Ready/주소/버전, Calico·CoreDNS·kube-proxy 상태를 검사한다. 이어서 매 실행 고유한 임시 namespace에 워커별 HTTP Pod/Service를 만들어 DNS와 6방향 워커 간 응답을 검사하고 `always`에서 해당 namespace만 삭제한다. 운영 namespace를 지우거나 서버를 재부팅하지 않는다. API 장애로 정리 실패 시 출력된 metaverse-verify-* namespace를 확인해 정리한다. busybox 이미지를 내려받을 수 있어야 한다.

verify-kubernetes.yml은 실제 Calico IPPool의 Pod CIDR·natOutgoing 활성도 확인한다. 홈서버 Kafka 검사는 위의 선택 옵션으로 실행하며 실제 Spark·S3·OIDC·작업별 NetworkPolicy·모니터링·자동 확장은 포함하지 않는다. [Kubernetes 검증 기록](../../../docs/aws/kubernetes-validation.md)과 [Kafka TCP 중계 검증](../../../docs/aws/kafka-proxy-validation.md)에 로컬 검사와 미검증 범위를 구분했다.

### 초기화 전 이미지 다운로드가 S3 403으로 실패할 때

registry.k8s.io는 AWS에서 Kubernetes 이미지를 받으면 해당 리전의 공개 S3 버킷으로 연결한다. 데이터 버킷만 허용했던 Endpoint 정책에 공개 이미지 읽기 예외를 추가했다. Terraform platform의 계획에서 계정 2~5의 S3 Endpoint 정책 4개만 변경되는지 확인하고 적용한 다음 kubernetes.yml → verify-kubernetes.yml을 다시 실행한다. EC2 삭제나 kubeadm reset은 필요하지 않다.

control 역할은 admin.conf가 없을 때 이미지 다운로드를 별도 task로 먼저 수행해 403 같은 오류를 보여준다. init 단계의 no_log는 유지한다. 원인·검증 범위는 [Kubernetes 검증 기록](../../../docs/aws/kubernetes-validation.md)을 따른다.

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

Docker Engine·CLI·Buildx는 마스터에만 설치한다. containerd·kubeadm·Calico는 Kubernetes 진입점에서 설치하며 Kubernetes의 Spark 배포는 아직 포함하지 않는다. exporter는 monitoring.yml로 설치하며 .206 Prometheus의 HTTPS 중계·수집 설정은 후속이다. 홈서버의 WireGuard 적용은 후속 범위다.

### 마스터의 Docker 사용

Docker Engine·CLI는 `29.9.3`, Buildx는 `0.38.1`의 Ubuntu noble 패키지로 고정하고 hold한다. 기존 Docker 공식 저장소와 containerd.io 2.4.2를 사용한다. Docker가 있다는 이유만으로 마스터 설치를 거부하지 않으며, 다른 버전이나 배포판 충돌 패키지는 자동 삭제·업그레이드하지 않고 사전 검사에서 중단한다. 워커·Nginx·배스천에는 Docker를 추가하지 않는다.

`ubuntu`를 docker 그룹에 추가하고 Ansible SSH 연결을 갱신한다. 이미 열려 있는 사용자 터미널은 재접속해야 새 그룹이 반영된다. docker 그룹은 호스트 관리자 수준의 권한이므로 기존 관리자 ubuntu만 대상으로 한다. 비밀 토큰과 Docker 로그인 파일은 Ansible·Git에 넣지 않는다.

```bash
# 마스터에 ubuntu로 SSH 접속한 뒤
docker version
docker buildx version
docker login --username <Docker-Hub-사용자명>
```

로그인 프롬프트에는 Docker Hub 토큰을 직접 입력한다. 이 로그인은 이미지 build/push용이며 Kubernetes Pod의 비공개 이미지 다운로드에는 별도의 imagePullSecrets가 필요하다.

Docker의 systemd cgroup과 `ip-forward-no-drop: true`를 설정해 Docker가 호스트 FORWARD 기본 정책을 DROP으로 바꾸지 않게 한다. 기존 `/etc/docker/daemon.json`이 다른 내용이면 덮어쓰지 않고 검토를 요구한다. 패키지 설치 중 자동 시작을 막고 설정 검증 후 Docker를 시작한다. Docker API의 TCP 수신이나 SG 규칙은 추가하지 않는다. kubelet은 기존 containerd CRI 소켓을 계속 사용하며, Docker 시작 후 CRI RuntimeReady를 다시 확인한다.

`verify-kubernetes.yml`은 마스터에서 ubuntu의 Docker 접근·버전·Buildx·설정을 확인하고, 외부 이미지를 받지 않는 FROM scratch 이미지 빌드를 시험한다. 실행별 임시 이미지와 디렉터리만 정리하며 전체 prune은 하지 않는다. 이후 기존 4노드·DNS·워커 간 통신 검사를 수행한다. Docker 설치 변경은 로컬 검증만 수행했으며 실제 EC2 설치·빌드·네트워크 공존 검증은 아직이다.

## EC2 호스트 지표 제공

`monitoring.yml`은 preflight 후 기본 EC2 6대(Nginx·배스천·마스터·워커 3대)에 Ubuntu 24.04의 `prometheus-node-exporter` 패키지를 설치한다. `run-ansible.sh`가 edge 검증 다음에 exporter 설치·검증을 호출한다. Terraform만 실행하면 패키지가 설치되는 것은 아니다.

- Ubuntu 저장소 패키지를 `state: present`로 설치한다. upstream 버전을 고정하거나 이미 설치한 패키지를 매번 강제 업그레이드하지 않는다. 권장 부가 textfile 수집 패키지는 설치하지 않는다.
- 기본 collector를 유지하며 cpu·meminfo·filesystem·diskstats를 명시적으로 활성화한다. CPU·메모리·마운트된 파일시스템 용량/여유 공간·블록 장치 읽기/쓰기 바이트·횟수·IO 시간 지표를 제공한다. 미마운트 EBS 파일시스템 사용량·S3 용량·Windows 자원·Pod별 자원은 포함하지 않는다.
- `inventory/group_vars/all/monitoring.yml`의 포트는 Terraform과 같은 **9105**다. 이번 역할은 9105만 허용하며 변경 시 SG와 함께 검토한다. 배스천은 `127.0.0.1`, 나머지는 인벤토리 사설 IP에서만 받는다. 기존 SG에는 배스천 → 나머지 5대의 9105 접근 규칙이 있다.
- 설치 중 기본 서비스 자동 시작을 막는다. `/etc/systemd/system/prometheus-node-exporter.service.d/90-metaverse.conf`로 실행 인자를 관리하며 배포판 서비스와 사용자(prometheus)를 사용한다. 이 override의 ExecStart가 `/etc/default/prometheus-node-exporter`의 ARGS 대신 적용된다. 설치/설정 변경 때만 재시작하고 부팅 시 자동 시작한다. 다른 방화벽 규칙은 바꾸지 않는다.
- `verify-monitoring.yml`은 서비스 활성·자동 시작과 **배스천에서 각 대상의 /metrics**를 검사한다. CPU·RAM·루트 파일시스템·디스크 IO 샘플과 네 collector 성공을 요구한다. 실제 재부팅·부하 생성은 하지 않는다.

새 EC2 IP로 인벤토리를 갱신한 뒤 WSL에서 실행한다. 설치 명령은 실제 서버를 변경한다.

```bash
cd /mnt/c/database/srcs/aws/ansible
export ANSIBLE_CONFIG="$PWD/ansible.cfg"
runner="$HOME/.cache/aws-ansible-import-check/bin/ansible-playbook"
"$runner" monitoring.yml
"$runner" verify-monitoring.yml
```

원격 접속 없는 점검에는 `-i inventory/hosts.example.yml --syntax-check` 또는 `--list-hosts`를 붙인다. 설치 역할은 `--check`를 거부한다. 반복 실행은 기존 설치를 유지하고 서비스/설정을 복구한다.

현재 구현 구간은 **배스천 → EC2 exporter(사설 HTTP)**다. 최종 외부 경로인 `.206 Prometheus → HTTPS → 배스천 Nginx → exporter`의 HTTPS listener·인증서·홈 공인 IP 제한·Prometheus 수집 설정은 아직 추가하지 않았다. kubelet HTTPS·인증/RBAC·kube-state-metrics·Grafana·Spark 처리량도 후속이다. Spark 이미지와 코드는 변경하지 않는다.

CPU 비율과 디스크 읽기/쓰기 속도는 누적 카운터에 `rate(...[5m])`를 적용해 계산한다. RAM은 `MemTotal`과 `MemAvailable`, 파일시스템은 `node_filesystem_size_bytes`와 `node_filesystem_avail_bytes`로 확인한다. exporter는 이력 저장을 하지 않으므로 .206 수집 연결 전에는 기록이 쌓이지 않는다.

선택적 PostgreSQL 3대는 별도 인벤토리/진입점이므로 이번 기본 6대 실행에 포함하지 않는다. DB 생성 시 같은 역할과 수집 경로를 연결해야 한다. [로컬 검증 기록](../../../docs/aws/node-exporter-validation.md)을 참고한다.
