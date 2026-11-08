# AWS WireGuard·Nginx 구현 및 검증

> 아래는 최초 구현 당시 기록이다. 2026-11-08에 워커 터널을 제거하고 배스천 Nginx TCP 중계로 변경했다. 현재 경로·검증 범위는 [Kafka 중계 검증](kafka-proxy-validation.md)을 따른다.

기준일: 2026-11-07. 시작 브랜치 `infra;#3`, HEAD `74045ef`. 이전 Ansible 재사용 변경 13개 파일은 이미 스테이징되어 있었다. Terraform 실행 스크립트·관련 문서, docs/ansinle 파일 2개 삭제는 기존 변경으로 유지한다. 이번 작업에서 Terraform·홈서버 소스는 수정하지 않는다.

## 구현한 범위

- [edge.yml](../../srcs/aws/ansible/edge.yml): Nginx·배스천·워커 3대에 키 준비 → 터널·전달 규칙 → Nginx 순서로 구성한다. 컨트롤 노드는 제외한다.
- 앱 10.200.0.0/24, Kafka 10.200.1.0/24를 사용자 확인 후 반영했다. EC2 인터페이스에는 개별 /32를 사용한다. 기본 경로와 S3 경로는 변경하지 않는다.
- 각 EC2에서 키를 생성·보존하고 공개키만 호스트 사이에 교환한다. 개인키는 설정 생성 중 Ansible 메모리에서 처리하나 로그·diff·제어 PC 파일·fact cache에 기록하지 않는다.
- 전용 nft 테이블에서 WireGuard UDP 출발지와 터널 전달을 제한한다. 다른 방화벽 테이블·SSH 설정·관리자 키는 변경하지 않는다. wg-quick·방화벽·Nginx 자동 시작을 구성한다.
- Nginx 기본값은 HTTP 점검 페이지·7개 공인 IP 제한이다. 도메인은 bootcampmetaverse.site, DNS 업체는 가비아다. 사용자의 결정에 따라 DNS·인증서 준비는 나중에 한다. TLS·앱 프록시는 기본 비활성이며 준비된 인증서와 명시적 앱 경로가 있어야 켤 수 있다.
- [verify-edge.yml](../../srcs/aws/ansible/verify-edge.yml): 서비스별 활성·자동 시작, 터널·방화벽, 워커→배스천 ping, Nginx 구문·상태·접근 제한을 점검한다.

## 로컬 검사 근거

실제 AWS·홈서버에 접속하거나 배포·재부팅하지 않았다. Ansible 구문 검사는 임시 ansible-core 2.19.3, 네트워크 검사는 WSL의 격리된 네트워크 네임스페이스에서 수행했다. 로컬 WSL은 목표 Ubuntu 24.04 EC2와 다른 환경이므로 패키지·systemd의 실제 배포 검증을 대신하지 않는다.

| 검사 | 확인 결과 |
| --- | --- |
| Ansible 구문·대상 | edge.yml·verify-edge.yml 구문 통과. 설치 대상 5대, Nginx 대상 1대 확인 |
| 기본 설정 렌더링 | 일회용 테스트 키로 AWS 5대의 WireGuard·nft 및 Nginx 설정 생성 성공 |
| WireGuard 실제 파싱·경로 | 격리된 커널에서 5개 설정 각각 wg-quick up/down 성공. 워커의 Kafka 주소 경로가 wg-data이며 기본 경로를 변경하지 않음 |
| nft 실제 파싱·반복 적용 | 5개 설정 -c 검사·반복 로드 성공, 별도의 preserve_me 테이블 유지 확인 |
| HTTP 접근 제한 | 허용 출발지 200, 비허용 출발지 403, X-Forwarded-For 위조 403 |
| 상태 확인 경로 | loopback /healthz 200, 허용 웹 IP라도 /healthz는 403 |
| 후속 홈 피어 입력 | 일회용 홈 공개키를 등록한 5개 WireGuard 설정도 up/down 성공 |
| TLS·프록시 선택 기능 | 테스트 인증서·로컬 모의 앱으로 nginx -t, HTTPS 프록시, Host·X-Forwarded-For·Proto·Upgrade·Connection 전달 확인 |
| TLS 접근 제한 | 비허용 출발지 HTTPS 403. TLS 프록시를 켜도 HTTP는 점검 페이지 유지 |
| 입력 검증 | 기본·홈 피어/TLS 입력 통과. 포트 22·미구현 Pod CIDR·TLS 없는 프록시 입력은 assert에서 거부 |
| 정적 검사 | AWS Ansible YAML 25개 중복 키·파싱, Jinja 6개 파싱 통과 |
| 문서 대응 | 작업 디렉터리 AWS 소스·파일별 문서 79:79 일치. 기존 미커밋 Terraform 스크립트 1쌍 포함. 관련 로컬 Markdown 링크 1,319개 존재 검사 통과 |

테스트 인증서는 로컬 검사 전용이며 배포 파일·운영 인증서에 포함하지 않는다. HTTP 테스트의 첫 실패는 테스트 문서 경로의 부모 홈 디렉터리 접근 권한 문제였고, 격리 테스트의 문서 경로를 /tmp로 바꾼 뒤 접근 제어 검사를 통과했다. 운영 문서 경로는 /var/www/metaverse-maintenance다.

## 아직 검증하지 않은 것

- 실제 EC2의 SSH·패키지 설치·전체 Ansible 반복 적용·WireGuard handshake와 워커→배스천 왕복, 재부팅 후 서비스 복구.
- 홈서버 터널·앱·Kafka 리스너·advertised.listeners·실제 Kafka 데이터 소비.
- 가비아 DNS, 운영 인증서 발급·갱신, 외부에서의 HTTPS 검증, OIDC 공개 문서.
- 이 기록 당시 Kubernetes·Calico·Spark Pod의 경로·SNAT·NetworkPolicy는 미구현이었다. 이후 Pod CIDR 전달·Kafka 전용 SNAT을 추가한 로컬 검사와 현재 미검증 범위는 [Kubernetes 검증](kubernetes-validation.md)을 따른다. 실제 홈서버 Kafka·Spark 통신은 아직 검증하지 않았다.

이번 변경에는 Python·PowerShell 소스가 없다. 기존 PowerShell용 지정 분석기는 없으며 이전 스크립트의 해당 검증 미완료 상태를 유지한다. YAML·템플릿은 위 검사와 별도로 파싱·중복 키·파일별 문서 대응을 확인한다.

동작 참고: [WireGuard 키·keepalive 공식 안내](https://www.wireguard.com/quickstart/), [Nginx 접근 제한](https://nginx.org/en/docs/http/ngx_http_access_module.html).

[실행과 입력 안내](../../srcs/aws/ansible/README.md) · [AWS 구성](README.md)
