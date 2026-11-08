# 포트 구성 규칙

작성일: 2026-11-04

홈서버와 AWS에서 사용할 포트 배정 기준을 정리한다. 아래 값은 합의한 구성 계획이며, 실제 서비스나 방화벽에 적용된 상태를 의미하지 않는다.

## 공통 기준

- 서비스의 기존 기본 포트보다 5 높은 값을 프로젝트 기준값으로 사용한다.
- HTTP `80`과 HTTPS `443`은 예외로 유지한다.
- Kafka AWS 경로도 예외다. 배스천 Nginx 사설 TCP `19092`·`19093`·`19094`가 각각 홈서버 `.201`·`.202`·`.203`의 WireGuard TCP `9094`로 연결한다. 기존 LAN `9092`와 Windows `9097`은 유지하며 AWS listener만 별도로 추가한다. Windows TCP 포트 프록시를 이 터널 경로에 추가하지 않는다.
- 2026-11-08 합의로 Kubernetes 내부 etcd·scheduler·controller-manager·kube-proxy 상태 포트도 기본값을 유지한다. 노드 간 API·kubelet·VXLAN은 기존 +5 값을 사용한다. PostgreSQL·HAProxy 포트 기준은 이 변경 대상이 아니다.
- 홈서버는 Windows 수신 포트만 높이고, WSL 내부 서비스 포트는 기본값을 유지한다.
- AWS Ubuntu는 서비스 자체의 수신 포트를 기본값보다 5 높게 설정한다.
- 최종 포트값을 고정한다. 설정을 재적용할 때마다 5를 더하지 않는다.
- 동적 할당 포트와 아직 결정하지 않은 포트 범위는 별도로 정한다.

## 환경별 적용 방식

| 구분 | 홈서버 Windows + WSL | AWS Ubuntu |
| --- | --- | --- |
| 외부 연결을 받는 포트 | Windows에서 기존 기본값 +5 | Ubuntu 서비스에서 기존 기본값 +5 |
| 서비스 내부 수신 포트 | WSL 기본값 유지 | 서비스 자체의 수신 포트 변경 |
| 전달 방식 | Windows 포트 프록시 → WSL 서비스 | 변경한 서비스 포트로 직접 수신 |
| SSH | Windows `27` → WSL `22` | Ubuntu SSH `27` |
| HTTP | Windows `80` → WSL `80` | `80` |
| HTTPS | Windows `443` → WSL `443` | `443` |

AWS의 변경값은 Ubuntu의 기본값이 아니라 우리 프로젝트에서 설정할 값이다. AWS에서는 홈서버의 Windows → WSL 전달을 위한 포트 프록시를 사용하지 않는다.

## 홈서버 포트 배정

홈서버 주소는 `192.168.0.199`부터 `192.168.0.206`까지다. 해당 서비스를 운영하는 장비에만 포트를 배정한다.

| 대상 | 서비스 | Windows 수신 | WSL 목적지 |
| --- | --- | ---: | ---: |
| `.199`~`.206` | WSL SSH | 27 | 22 |
| `.201`·`.202`·`.203` | PostgreSQL | 5437 | 5432 |
| PostgreSQL 구성요소 배치 대상 | Patroni REST API | 8013 | 8008 |
| PostgreSQL 구성요소 배치 대상 | etcd 클라이언트 | 2384 | 2379 |
| PostgreSQL 구성요소 배치 대상 | etcd 멤버 간 통신 | 2385 | 2380 |
| PostgreSQL 구성요소 배치 대상 | HAProxy 쓰기 | 5005 | 5000 |
| PostgreSQL 구성요소 배치 대상 | HAProxy 읽기 | 5006 | 5001 |
| PostgreSQL 구성요소 배치 대상 | HAProxy 통계 | 7005 | 7000 |
| `.201`·`.202`·`.203` | Kafka 브로커 | 9097 | 9092 |
| `.201`·`.202`·`.203` | Kafka 컨트롤러 | 9098 | 9093 |
| Kafka Connect 배치 대상 | Kafka Connect REST API | 8088 | 8083 |
| HTTP 운영 장비 | HTTP | 80 | 80 |
| HTTPS 운영 장비 | HTTPS | 443 | 443 |

예: `192.168.0.201:9097`로 받은 연결을 해당 PC의 WSL 내부 IP의 `9092`로 전달한다. SSH `27`의 목적지는 Windows SSH가 아니라 WSL Linux SSH다.

위 표는 지금까지 합의한 포트 번호다. PostgreSQL과 Kafka의 목표 노드는 `.201`·`.202`·`.203`이며, Kafka Connect도 Kafka와 같은 위치에 배치하는 계획이다. Patroni·etcd·HAProxy의 세부 배치와 실제 허용 대상은 설치 계획에서 확인한다. 포트 번호가 있다는 이유로 모든 장비에 해당 포트를 열지 않는다.

DB는 PostgreSQL로 대체했으므로 이전에 논의한 MySQL `3306`·`3311` 또는 외부 매핑 포트는 현재 구축 목록에 넣지 않는다. 앱·Spark·모니터링 등 아래 미정 항목까지 포함한 전체 목록은 아직 완성되지 않았다.

Windows 포트 프록시는 [별도 실행 스크립트](../../srcs/set-up/windows-portproxy/README.md)로 조회·등록·갱신한다. 초기 예시는 노드 1~6(.201~.206)의 SSH와 노드 1~3의 클러스터 관련 포트이며, 2026-11-04 노드 1~4에 규칙을 적용하고 WSL SSH 접속을 확인했다. 노드 5~6은 미적용이며 클러스터 목적지 서비스는 검사 시 TCP 연결에 실패했다. WSL이 중지되어 있으면 자동 시작하지 않는다. 이 문서는 전달 기준을 기록한다. Ansible의 SSH 접속 정보, 노드가 알리는 접속 주소·포트, HAProxy 상태 검사, 앱 DB 연결값, Kafka·Connect 연결값도 해당 환경의 기준에 맞춰야 한다.

## AWS 포트 배정

다음 포트는 해당 구성요소를 사용하는 경우 적용할 계획값이다. UDP 표시 외에는 TCP 기준이며, 목록에 있다는 이유만으로 인터넷에 공개하는 것은 아니다.

| 서비스 | 기존 기본값 | 프로젝트 설정값 |
| --- | ---: | ---: |
| SSH | 22 | **27** |
| Nginx HTTP | 80 | **80** |
| Nginx HTTPS | 443 | **443** |
| Kubernetes API | 6443 | **6448** |
| Kubernetes etcd 클라이언트 | 2379 | **2379 (내부 기본값)** |
| Kubernetes etcd 멤버 간 통신 | 2380 | **2380 (내부 기본값)** |
| Kubelet API | 10250 | **10255** |
| kube-scheduler | 10259 | **10259 (내부 기본값)** |
| kube-controller-manager | 10257 | **10257 (내부 기본값)** |
| kube-proxy 상태 확인 | 10256 | **10256 (loopback)** |
| Calico VXLAN (UDP) | 4789 | **4794** |
| WireGuard (UDP) | 51820 | **51825** |
| 노드 exporter | 9100 | **9105** |

서비스 수신 설정을 변경할 때 그 서비스를 호출하는 주소·포트, 상태 검사, 배포 설정도 같은 값으로 맞춘다. 구성요소별 변경 방법과 실제 연결은 구현 단계에서 검증한다.

AWS Kubernetes의 10255는 인증·인가되는 kubelet API다. 인증 없는 readOnlyPort는 0으로 비활성화한다. 내부 etcd·컨트롤 플레인 상태 포트를 위해 추가 SG 공개 규칙을 만들지 않는다.

### PostgreSQL을 AWS에 별도로 구축하는 경우

AWS PostgreSQL은 홈서버와 독립된 클러스터다. 아래는 해당 구성요소를 사용하는 경우의 수신 포트이며, 설치 노드 수·IP·허용 범위를 확정한 표는 아니다.

| 서비스 | 기존 기준값 | AWS 서비스 수신 |
| --- | ---: | ---: |
| PostgreSQL | 5432 | 5437 |
| Patroni REST API | 8008 | 8013 |
| etcd 클라이언트 | 2379 | 2384 |
| etcd 멤버 간 통신 | 2380 | 2385 |
| HAProxy 쓰기 | 5000 | 5005 |
| HAProxy 읽기 | 5001 | 5006 |
| HAProxy 통계 | 7000 | 7005 |

Kubernetes용 etcd와 PostgreSQL용 etcd를 같은 인스턴스로 운영한다고 정한 것은 아니다. 실제 배치와 수신 주소가 겹치는지는 배치 확정 시 확인한다.

PostgreSQL Ansible의 HAProxy 기본 구성은 Primary/Replica 분기와 상태 검사만 활성화한다. 표의 통계 `7000`·`7005`는 번호 배정 기록이며, 이번 역할에서 통계 화면을 열거나 해당 포트를 수신하지 않는다.

## 아직 정하지 않은 항목

- 이동·서비스·광고 서버의 실제 앱 수신 포트와 프로토콜.
- 포인트 동기화 PC의 자체 수신 서비스 유무와 포트.
- Prometheus·Grafana 사용은 확정했으며, 수집 에이전트·화면 접근 및 Jenkins 연결 방식에 따른 상세 포트는 미정.
- Spark 실행 방식에 따른 서비스 포트와 동적 할당 포트의 고정값.
- Kubernetes NodePort 사용 여부와 포트 범위.
- Calico VXLAN UDP 4794는 확정했으며, 추가 구성 요소를 사용할 경우 필요한 포트는 별도 확인.
- 추가 서비스 포함 여부와 전체 포트 목록.
- 각 포트를 허용할 출발지·목적지, 실제 바인딩 주소와 공개 범위.

미정 항목은 임의로 번호를 배정하지 않는다. 확정한 AWS 보안 그룹은 Terraform에 반영했으며, 실제 서비스 수신 포트와 호스트 방화벽 적용은 후속 Ansible 작업이다.

## 관련 문서

- [전체 구성 계획](../architecture.md)
- [방화벽 규칙](firewall-rules.md)
- [보안 규칙](security-rules.md)

Kubernetes의 기존 기본값 참고: [공식 포트 및 프로토콜 문서](https://kubernetes.io/docs/reference/networking/ports-and-protocols/). 프로젝트 설정값은 해당 기본값에 합의한 포트 배정 규칙을 적용한 값이다.
