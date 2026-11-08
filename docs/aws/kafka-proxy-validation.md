# Kafka 배스천 TCP 중계 변경 검증 — 2026-11-08

[실행 안내](../../srcs/aws/ansible/README.md) · [파일별 라우팅](../conf-routing/aws/README.md)

브랜치 `infra;#3`, HEAD `4961486`의 기존 작업에 이어 변경했다. 이전 Kubernetes·공개키 및 PostgreSQL·HAProxy 스테이징, Terraform SSH 수정·실행 스크립트와 파일 삭제는 기존 변경으로 보존한다. 이번 범위는 AWS Kafka 접속 경로와 관련 검사·문서다. 실제 AWS 생성·변경이나 홈서버 적용은 하지 않았다.

## 구현한 경로

```text
Spark Pod → Calico natOutgoing → 워커 사설 IP
          → 배스천 사설 Nginx TCP 19092 / 19093 / 19094
          → 배스천 WireGuard 10.200.1.1
          → Kafka 10.200.1.201 / .202 / .203 :9094
```

- Terraform은 워커 사설 서브넷 3개 × 중계 포트 3개의 배스천 수신과 대응 워커 송신을 허용한다. 이전 워커 WireGuard UDP 규칙은 제거했다. Kafka 중계 포트를 인터넷에 공개하지 않는다.
- `edge.yml`은 워커의 이전 프로젝트 터널만 정리한 뒤 Nginx·배스천 터널과 TCP 중계를 구성한다. 개인키·다른 nft 테이블·Kubernetes IP forwarding 값은 보존한다. 배스천은 IP forwarding 대신 Nginx 로컬 TCP 연결로 중계한다.
- 브로커별 포트는 1:1 대응이며 `proxy_bind=10.200.1.1`을 사용한다. 배스천 wg-data 출력은 Kafka TCP 9094·ICMP 외 차단한다. 앱 .199/.200 터널·웹 점검 페이지는 유지한다.
- `verify-kubernetes.yml`은 실제 Calico IPPool의 natOutgoing을 검사한다. `kafka_verify_home=true`일 때 워커별 Pod에서 브로커별 Kafka ApiVersions 응답을 확인한다. 기본값은 홈서버 검사를 생략한다.

## 로컬 검사 결과

| 검사 | 결과·범위 |
| --- | --- |
| Terraform | Terraform 1.17.1 / AWS provider 6.72.0의 fmt·validate 및 provider mock 테스트 6개 통과. 실제 AWS API 적용 없음 |
| Ansible | ansible-core 2.19.3으로 edge·verify-edge·kubernetes·verify-kubernetes 구문 검사 통과 |
| 입력 차단 | 실제 입력 검사 task의 정상값 통과, 전체 공개 CIDR 거부, edge 부분 인벤토리와 check 모드의 변경 전 중단 확인 |
| 템플릿·피어 | `tests/kafka-proxy.yml`로 합성 키를 사용해 AWS 2대 설정 렌더링. 앱 2개/Kafka 3개 공개키·AllowedIPs와 워커 피어 제거 확인 |
| Nginx·nft | WSL 격리 namespace에서 실제 Nginx 1.28.3 stream 파서·시작·reload 및 nft 반복 적용 통과. 별도 nft 테이블 보존 확인 |
| 브로커별 전달 | 워커/배스천/Kafka 역할의 namespace 3개에서 중계 포트마다 지정 브로커 TCP 9094로 연결되고 backend가 출발지 10.200.1.1을 관측함 |
| 차단 | 비허용 10.82.10.10 출발지의 Nginx 연결과 배스천 → Kafka TCP 5432 연결 차단 확인 |
| 프로토콜 fixture | 테스트 TCP 서버가 Kafka ApiVersions v0 요청을 받아 correlation ID 42·오류 코드 0 응답. 실제 Kafka 브로커나 소비 검증은 아님 |

WSL 검사는 veth로 WireGuard 복호화 이후 구간을 모사했다. 실제 암호화 터널·AWS 피어링·SG·Calico Pod 통신을 통과한 검사는 아니다. 로컬 Nginx 환경도 배포 대상 Ubuntu 24.04와 다르다. 테스트용 stream 모듈은 다운로드·추출만 했고 호스트 패키지·서비스를 변경하지 않았다. 테스트 프로세스와 namespace는 종료 시 정리했다.

재현 가능한 렌더링 검사는 관리 PC WSL의 `srcs/aws/ansible`에서 실행한다.

```bash
export ANSIBLE_CONFIG="$PWD/ansible.cfg"
ansible-playbook -i inventory/hosts.example.yml tests/kafka-proxy.yml
```

## 실제 적용 전에 남은 작업

1. Terraform 계획 확인·적용 후 새 출력으로 Ansible 인벤토리와 Kafka 중계 CIDR·포트를 맞춘다.
2. 홈서버는 WireGuard 피어·10.200.1.1 출발지 제한을 확인하고 기존 LAN listener를 보존하면서 AWS listener 9094를 추가한다. 각 AWS advertised.listeners는 해당 **배스천 사설 IP:19092/19093/19094**다.
3. AWS edge → Kubernetes 설치 후 선택 검증으로 홈서버 TCP·9개 Pod Kafka 경로를 확인한다. 재부팅 복구·반복 적용도 실제 EC2에서 확인한다.
4. Kafka Metadata의 광고 주소, Spark 실제 읽기·체크포인트·S3 저장 및 OIDC·NetworkPolicy를 별도로 검증한다. ApiVersions 응답만으로 데이터 파이프라인 완료를 선언하지 않는다.
