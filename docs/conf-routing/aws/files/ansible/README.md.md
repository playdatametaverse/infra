# ansible/README.md

[소스](../../../../../srcs/aws/ansible/README.md) · [AWS 목록](../../README.md)

ansible.cfg·예제 인벤토리·preflight.yml, edge.yml·verify-edge.yml, kubernetes.yml·verify-kubernetes.yml의 실행 방법을 안내한다. 인프라 재생성 뒤 인벤토리를 갱신하고 edge → Kubernetes 순서로 설치한다. 터널 키 보존·배스천 Kafka TCP 중계·Calico natOutgoing, Nginx 점검 페이지·TLS 조건, 버전·대역·포트·스왑·재실행 보호와 실제 배포 미검증 범위를 구분한다. 기존 공통 역할의 SSH·네트워크 차이는 그대로 기록한다.

이번 가져오기 작업에서 작성한 안내·관리 파일이다.

마스터 전용 Docker Engine·CLI·Buildx 설치 순서, ubuntu의 docker 그룹과 재접속, Hub 로그인과 Pod imagePullSecrets의 구분, 기존 containerd CRI 유지 및 Docker 빌드 검증을 안내한다. Docker 변경의 실제 EC2 적용은 아직이다.

run-ansible.sh의 한 번에 실행하는 명령을 안내한다. 기존 실행 파일과 실제 인벤토리를 사용해 edge 설치·검증 → exporter 설치·검증 → Kubernetes 설치·검증 순서로 진행하며 실패 시 중단한다.

2026-11-08 재생성된 EC2 주소를 Git 제외 hosts.local.yml에 반영하고 6대의 SSH·Python·Ubuntu·sudo 사전 점검을 완료했다. edge·Kubernetes 설치 완료와 구분한다. 실제 접속 주소와 개인키는 대응 문서에 복사하지 않는다.

검증 범위와 실행 전 제약은 AWS 목록의 검증 기록 및 해당 하위 README를 따른다.

2026-11-08 Kubernetes 배포 후 실제 4노드 Ready·기본 구성·DNS·6방향 워커 간 Service 통신 검사를 수행했다. readOnlyPort 생략 처리 수정과 상세 결과는 Kubernetes 검증 기록을 따른다. 홈서버·Spark·S3 통신과 재부팅 후 복구는 별도 확인 대상이다.

Kubernetes 배포 중 이미지 다운로드의 S3 403이 발생하면 Terraform의 지역 Kubernetes 공개 이미지 읽기 예외를 먼저 적용하고 Kubernetes 설치·검증을 재실행한다. 초기화 전 이미지 다운로드 오류는 별도 task에서 표시하고 init 토큰은 계속 숨긴다. 노드 준비 통과와 클러스터 설치 완료를 구분한다.

Kafka AWS 경로는 워커 사설 TCP → 배스천 Nginx stream → WireGuard → 홈서버 TCP 9094다. 워커 터널은 제거하고 배스천의 브로커별 19092·19093·19094를 사용한다. 최신 실행 조건과 검증 한계는 소스 README를 따른다.

monitoring.yml·verify-monitoring.yml의 단독 실행과 전체 래퍼 연결, 배포판 exporter 패키지·사설/loopback 9105·systemd 자동 시작·배스천 경유 지표 검사를 안내한다. .206 HTTPS 중계·Pod 지표와 실제 EC2 적용은 후속이다.
