# AWS node_exporter 검증

2026-11-08, 브랜치 `infra;#3`, 시작 HEAD `00a328f`. 기존 PostgreSQL·Docker·Spark 스테이징 및 Terraform 실행기 미스테이징 변경은 보존한다. 이번 범위는 AWS 기본 EC2 6대의 호스트 지표 설치·검증과 실행 연결이다.

## 구현

- monitoring.yml이 preflight 후 Nginx·배스천·마스터·워커 3대에 Ubuntu prometheus-node-exporter 패키지를 설치한다. 배포판 업데이트를 사용하며 별도 upstream 버전 고정은 하지 않는다.
- 배스천 loopback 및 나머지 사설 IPv4의 9105로 수신한다. systemd override가 cpu·meminfo·filesystem·diskstats를 명시하며 기본 collector는 유지한다. 부가 수집 스크립트 패키지나 Spark 이미지 변경은 없다.
- run-ansible.sh에 exporter 설치·검증을 edge 검증과 Kubernetes 설치 사이에 연결했다. verify-monitoring.yml은 배스천에서 대상별 HTTP 지표를 읽고 실제 샘플·collector 성공을 검사한다.
- Terraform security.tf에 이미 배스천에서 다른 5대의 9105로 접근하는 송수신 규칙이 있으므로 이번 작업은 Terraform을 변경하지 않았다.

## 로컬 검증

- WSL의 기존 Ansible 가상 환경에서 설치·검증 플레이북 syntax-check 통과. list-hosts로 기본 6대 확인. Bash 실행기 bash -n 통과.
- 예제 인벤토리 6대를 connection: local로 렌더링해 systemd ExecStart 주소를 확인했다. 배스천 위임 작업에서도 나머지 노드 주소가 각각 유지되고 배스천 자신만 127.0.0.1을 쓰는지 확인했다. AWS SSH는 실행하지 않았다.
- 임시 Ubuntu 24.04 컨테이너에서 배포판 패키지 `1.7.0-1ubuntu0.3`을 설치했다. 패키지의 서비스 실행 경로·prometheus 사용자·EnvironmentFile을 확인했다. 제안한 플래그로 바이너리를 실행해 CPU·MemTotal·MemAvailable·디스크 읽기/쓰기 바이트 및 횟수 샘플과 네 collector 성공을 확인했다. 시작 직후 연결 재시도 후 응답했고 임시 컨테이너는 제거했다. 이 버전은 검증 당시 저장소 버전이며 코드의 고정 버전은 아니다.
- 컨테이너 검사는 EC2의 실제 EBS 루트 마운트나 systemd 부팅 검증을 대신하지 않는다. 실제 설치 후 verify-monitoring.yml은 루트 파일시스템 용량·여유 공간 샘플도 요구한다.
- 신규 소스 4개와 파일별 라우팅 문서 4개를 대응시켰다. 검증 당시 작업 디렉터리는 이전 미커밋 작업까지 포함해 소스 총 109개였다. 이번 exporter 변경은 소스 4개를 추가한다. Python·PowerShell 제품 소스는 변경하지 않았다.

## 남은 적용과 검증

이번 작업에서는 AWS 자원 생성·Ansible 원격 적용·재부팅을 수행하지 않았다. .206 Prometheus의 HTTPS 수집, 배스천 Nginx HTTPS listener·인증서·홈 공인 IP 제한, kubelet 인증/RBAC와 Pod별 지표, Grafana 대시보드는 아직 구현/검증하지 않았다. exporter 자체는 시계열을 저장하지 않는다.

선택 PostgreSQL 3대는 별도 인벤토리이므로 이번 기본 6대 실행에 포함하지 않는다. 디스크 파일시스템 지표는 마운트된 디스크 대상이며 S3 용량 지표가 아니다.

[실행 안내](../../srcs/aws/ansible/README.md) · [파일 지도](../conf-routing/aws/README.md) · [Ubuntu 패키지](https://packages.ubuntu.com/noble/prometheus-node-exporter) · [공식 collector 설명](https://github.com/prometheus/node_exporter)
