# AWS Kubernetes Ansible 검증 — 2026-11-08

> 아래 기록의 워커 WireGuard·Kafka 전용 Pod SNAT은 이후 배스천 Nginx TCP 중계와 Calico natOutgoing으로 대체했다. 현재 경로와 추가 검사 범위는 [Kafka 중계 검증](kafka-proxy-validation.md)을 따른다.

[실행 안내](../../srcs/aws/ansible/README.md) · [AWS 파일 목록](../conf-routing/aws/README.md)

## 작업 범위

브랜치 `infra;#3`, HEAD `4961486`에서 시작했다. 기존 Terraform SSH 수정·실행 스크립트·라우팅 문서 변경과 docs/ansinle 파일 삭제를 유지했다. 작업 중 사용자가 별도로 수정하는 PostgreSQL·Patroni·HAProxy 소스는 읽거나 변경·스테이징하지 않는다.

Kubernetes 설치·검증 진입점, 공통 변수, 단일 설치 역할과 템플릿을 추가했다. 기존 WireGuard는 로컬 Calico Pod → 명시한 Kafka IP/포트의 전달·SNAT만 확장했다. API 6448·kubelet 10255·VXLAN 4794는 유지하고 사용자 승인으로 내부 etcd·scheduler·controller-manager·kube-proxy 상태 포트는 기본값을 사용한다.

AWS platform은 사용자의 삭제 요청에 따라 EC2 6대·EBS 6개를 포함한 Terraform 309개 항목이 삭제됐고 원격 state 목록이 비었음을 확인했다. 별도 state 버킷은 남아 있다. **이 작업은 코드 작성과 로컬 검사이며 AWS 재생성·실제 Ansible 배포를 하지 않았다.**

## 로컬에서 확인한 내용

- 기존 WSL의 ansible-core 2.19.3으로 kubernetes.yml, verify-kubernetes.yml, 변경된 edge.yml의 syntax-check를 수행했다. 실제 접속에 쓰지 않는 예제 인벤토리로 템플릿을 렌더링했다.
- 공식 Kubernetes v1.35.9 kubeadm/kubectl 파일을 각각 공식 SHA256과 대조해 로컬 캐시에 받았다. kubeadm config validate에서 마스터 Init/Cluster/Kubelet/KubeProxy 구성과 워커별 Join 구성이 통과했다. images list에서 pause 3.10.1 등 해당 버전 이미지를 확인했다. init/join이나 이미지 실행은 하지 않았다.
- Docker 공식 Ubuntu noble amd64 containerd.io 2.4.2-3 패키지를 설치하지 않고 추출해 config dump 파서로 검사했다. 버전 4 설정 형식, CRI·runc·SystemdCgroup=true·CNI 경로·pause 이미지를 확인했다.
- Calico v3.33.0 원본 SHA256은 `2de8f47595fb9c41b3f47d7b767a1f8e72ecf84057af834738ff12689a234da5`다. kubectl kustomize로 패치된 38개 리소스를 생성했고 VXLAN Always/4794, IPIP 비활성, BGP probe 제거, InternalIP 선택, MTU 1380, NFT backend를 확인했다. API server-side apply/diff는 실제 클러스터에서 아직 실행하지 않았다.
- 설치 전 실제 task 두 개를 그대로 사용하는 읽기 전용 로컬 검사에서 정상 입력이 통과하고, Pod/VPC 대역 충돌·부분 인벤토리·check 모드 입력은 실패했다. 전체 설치 task를 localhost에서 실행하지 않았다.
- 격리된 WSL network namespace 3개(Pod/worker/broker)와 veth로 WireGuard 내부 패킷 경로를 모사했다. Kafka 9092 왕복 성공, 브로커가 관측한 출발지 10.200.1.11, 다른 포트·목적지·비 Calico 인터페이스 차단을 확인했다. 브로커에는 Pod 반환 경로를 추가하지 않았다.
- 별도 우선순위 100 NAT 규칙을 둔 상태에서도 우선순위 90의 Kafka 전용 SNAT이 먼저 적용됐다. nft 설정 5개 파싱 및 반복 적용에서 다른 테이블이 유지됐다. 시험 namespace와 내부 프로세스는 제거했다. 실제 Calico iptables와 실제 WireGuard 암호화 경로의 결합 검증을 대신하지 않는다.
- 최종 AWS YAML 32개를 중복 키 거부 방식으로 파싱했고, 작업 디렉터리 기준 소스/파일별 문서 91쌍 및 관련 로컬 Markdown 연결 494개를 확인했다. 기존 미커밋 run-platform.ps1 한 쌍을 포함한 수이며 외부 URL·앵커 자동 검사는 제외한다.
- containerd 2.4에서 빈 imports를 써도 기본 conf.d 경로가 유지됨을 파서로 확인했다. 빈 목록으로 차단했다고 가정하지 않고 설치 task에서 기존 conf.d/*.toml 파일이 있으면 중단하도록 수정했다. kubelet 실제 포트와 VXLAN 장치의 목적 포트도 배포 검증 항목에 넣었다.

## 후속 재검증 — 2026-11-08

사용자의 검증 요청으로 현재 코드를 다시 검사했다. 별도로 스테이징된 HAProxy·Patroni 변경은 유지하고 이번 재검증 대상에서 제외했다. 추가 코드 수정이 필요한 오류는 이번 검사에서 발견하지 않았다.

- 구문·실제 kubeadm/containerd 설정 파서·Calico Kustomize·대역/부분 실행/check 모드 방어 검사를 다시 통과했다. 격리 네트워크의 Kafka 9092 왕복·SNAT·목적지/포트/인터페이스 차단도 다시 통과했다.
- 실제 worker.yml task의 파일 경로만 일회용 디렉터리로 바꾸고 kubeadm 실행 파일을 모의 구현으로 대체해 3대 가입을 시험했다. 두 번째 실행에서는 토큰 생성·join 호출이 추가되지 않았다. 가입 실패를 주입한 경우에도 토큰 폐기와 임시 join 파일 삭제를 확인했다.
- 기존 클러스터 보호 assert를 그대로 실행해 동일한 식별자는 통과하고, 설치 식별자 없는 기존 kubelet.conf 및 API endpoint 변경은 거부되는 것을 확인했다.
- verify-kubernetes.yml의 컨트롤 플레인 task를 모의 kubectl로 실행해 노드 이름/IP/버전/포트 비교식과 6방향 Service 검사 반복을 확인했다. 정상 종료와 DNS 실패 양쪽에서 해당 실행이 만든 namespace만 정리됐다.
- 모의 kubeadm/kubectl 검사는 Ansible 분기·반복·정리를 검증하며 실제 가입·DNS·Pod 통신을 증명하지 않는다. AWS 재생성이나 원격 설치는 수행하지 않았다.

## 실제 배포에서 남은 확인

재생성된 Terraform 출력으로 인벤토리 갱신과 6대 SSH 사전 점검은 완료했다. 스왑 조회·crictl·S3 이미지 다운로드 보완 후 사용자 배포가 진행되어 마스터와 워커 3대가 가입했다. 이후 검증에서 kubeadm이 생략한 readOnlyPort 기본값 처리 오류를 수정했다. 실제 4노드 Ready·버전/IP, Calico VXLAN·CoreDNS·kube-proxy와 임시 Pod DNS/6방향 워커 간 Service 통신 검사를 통과했다. 상세 실행 결과는 아래 기록을 따른다. 설치 플레이북 전체 반복 적용과 재부팅 후 복구는 아직 미검증이다.

홈서버 Kafka 리스너·advertised.listeners·연결, Spark 배포·NetworkPolicy·S3 인증·OIDC 공개 문서·모니터링·자동 확장은 후속 범위다. Kubernetes 기본 서비스 계정 issuer를 AWS용 공개 issuer와 연결하는 작업도 workload-identity 단계에서 함께 구성해야 한다.

이번 소스 변경은 YAML/Jinja/TOML 템플릿이며 독립 Python/PowerShell 파일을 추가하지 않았다. 기존 지정 PowerShell 분석기는 여전히 없어서 이전 run-platform.ps1의 분석 미완료 상태를 유지한다.

## 스왑 유닛이 없는 EC2의 조회 실패 수정 — 2026-11-08

- 사용자 실행 로그에서 control의 systemctl list-unit-files --type=swap이 stdout·stderr 없이 종료 코드 1을 반환해 설치가 중단됐다. 실제 마스터·워커 4대 모두 같은 결과를 재현했고, 활성 스왑과 등록된 .swap 유닛이 모두 없음을 확인했다. 전체 unit-file 조회는 종료 코드 0이었다.
- 공통 준비 task를 전체 unit-file 조회 후 이름이 .swap으로 끝나는 행만 선택하도록 변경했다. ignore_errors나 종료 코드 1 일괄 허용은 추가하지 않았다. 기존 fstab 비활성화·발견된 swap unit mask·활성 swapoff·kubelet failSwapOn=true 요구는 유지한다.
- 수정한 실제 조회 task와 활성 스왑 조회를 4대에 읽기 전용으로 실행해 모두 ok=3, changed=0, failed=0을 확인했다. 빈 목록, 비스왑 유닛만 있는 목록, 실제 .swap 이름과 .swap.service 이름이 섞인 입력의 선택 검사도 통과했다. kubernetes.yml·verify-kubernetes.yml 구문 검사를 통과했다.
- 검사는 설치 전체를 재실행하거나 클러스터를 초기화하지 않았다. Kubernetes 설치·검증을 다시 실행해야 하며 Terraform 재생성은 필요하지 않다. 진단 및 테스트 자료는 Git 제외 srcs/aws/ansible/.local/swap-unit-fix/에 보관한다.

## crictl 설치 누락 수정 — 2026-11-08

- 사용자 실행에서 crictl을 찾지 못해 CRI 검사 재시도가 모두 실패했다. 컨트롤 노드의 apt-cache policy에서 cri-tools 미설치와 후보 1.35.0-1.1을 확인했고 containerd 서비스는 active였다. 현재 배포된 kubeadm 1.35.9-1.1 메타데이터에는 cri-tools 의존성 선언이 없었다.
- 공통 변수에 k8s_cri_tools_version=1.35.0-1.1을 추가했다. 공통 준비 역할에 기존 버전 검사, cri-tools 명시적 설치와 hold를 추가했다. CRI 검사를 삭제하거나 실패를 무시하지 않는다. [crictl 공식 안내](https://kubernetes.io/docs/tasks/debug/debug-cluster/crictl/)는 Kubernetes 버전에 대응하는 도구 설치와 CRI endpoint 지정을 설명한다.
- 실제 공통 task의 패키지 검사·설치·hold·CRI 검사 부분만 컨트롤 노드에서 실행했다. cri-tools 설치와 hold가 변경됐으며 crictl info 및 RuntimeReady 검사가 통과했다(ok=6, changed=2, failed=0). kubeadm init·워커 가입·클러스터 초기화는 실행하지 않았다.
- kubernetes.yml·verify-kubernetes.yml 구문 검사가 통과했다. 진단·제한된 적용용 파일은 Git 제외 srcs/aws/ansible/.local/cri-tools-fix/에 보관한다. 전체 Kubernetes 설치는 다시 실행해야 한다.

## Kubernetes 이미지 다운로드의 S3 Endpoint 차단 수정 — 2026-11-08

- 사용자 실행에서 노드 준비와 kubeadm config validate는 통과했지만 init은 no_log로 오류가 숨겨졌다. 실제 마스터에는 admin.conf·kubelet.conf·API/etcd static Pod 매니페스트·CA 인증서·etcd member 디렉터리가 없었다. containerd는 active였고 초기화 전 preflight dry-run은 종료 코드 0이었다.
- 실제 kubeadm config images pull에서 kube-apiserver:v1.35.9의 서울 S3 객체 요청이 403으로 실패했다. 같은 공개 객체의 로컬 HEAD 요청은 200이었다. 계정 2~5의 실제 S3 Endpoint 정책 모두 프로젝트 데이터 버킷만 허용했으므로 해당 공개 이미지 경로가 빠져 있었다. [AWS 공식 설명](https://aws.amazon.com/blogs/containers/changes-to-the-kubernetes-container-image-registry/)도 registry.k8s.io가 클라우드·리전에 맞는 저장소로 연결됨을 설명한다.
- Terraform account 모듈에 해당 리전의 prod-registry-k8s-io 버킷 중 containers/images/*의 s3:GetObject만 추가했다. 원래 데이터 버킷 Statement는 유지한다. 임의의 버킷·목록 조회·쓰기 권한을 허용하지 않으며 EC2 IAM 역할도 추가하지 않는다.
- control 역할에서 admin.conf가 없을 때 이미지 다운로드를 init 이전의 별도 task로 실행한다. 이 단계는 가입 토큰을 생성하지 않으며 403 등 오류를 표시한다. init의 no_log와 기존 클러스터의 init 건너뛰기는 유지한다. 자동 reset은 추가하지 않는다.
- Terraform fmt·validate, 기존 provider mock 테스트 6개, Kubernetes 설치·검증 플레이북 구문 검사를 통과했다. 실제 AWS plan은 **0 add / 4 change / 0 destroy**이며 계정 2~5의 S3 Endpoint만 in-place 수정한다. plan JSON으로 기존 데이터 버킷 Statement와 정책 이외 속성이 유지되고 새 권한이 공개 이미지 GetObject로 제한됨을 확인했다.
- AWS 정책 적용과 이후 이미지 다운로드·클러스터 설치 성공은 아직 검증하지 않았다. Terraform platform 적용 후 kubernetes.yml → verify-kubernetes.yml 순서로 다시 실행해야 한다. EC2 삭제·재생성이나 kubeadm reset은 이 오류 해결에 필요하지 않다. 진단 파일은 Git 제외 srcs/aws/ansible/.local/init-fix/, 실제 계획은 srcs/aws/terraform/.local/kubernetes-s3-fix.tfplan에 보관한다.

## readOnlyPort 생략 처리와 실제 클러스터 검증 — 2026-11-08

- 4노드의 저장된 kubelet config.yaml에서 readOnlyPort가 생략되어 검증 표현식이 실패했다. [Kubernetes v1.35.9 타입 정의](https://github.com/kubernetes/kubernetes/blob/v1.35.9/staging/src/k8s.io/kubelet/config/v1beta1/types.go)의 기본값은 0(비활성)이고 omitempty로 직렬화되므로 생략될 수 있다. 설치 템플릿에는 readOnlyPort: 0을 그대로 유지한다.
- 검증 표현식만 `cfg.readOnlyPort | default(0) == 0`으로 변경했다. 키가 없을 때만 기본값을 적용하며, 명시된 0 이외의 포트나 잘못된 문자열을 int 필터로 0으로 바꾸지 않는다. 인증 포트·익명 접근·Webhook 권한·스왑 검사는 유지한다.
- 실제 4노드의 저장 설정과 인증된 API의 kubelet configz를 대조했다. 기본값을 반영한 readOnlyPort=0, port=10255, anonymous.enabled=false, authorization.mode=Webhook, failSwapOn=true였다. 각 노드의 인증 없는 HTTPS /pods 요청은 모두 401로 거부됐다. 진단은 4대 모두 ok=4, changed=0, failed=0이었다.
- 수정한 verify-kubernetes.yml 구문 검사를 통과한 뒤 실제 4노드에서 실행했다. 서비스·스왑·kubelet·VXLAN 4794, 정확한 4노드/IP/v1.35.9/Ready, Calico·CoreDNS·kube-proxy, 단일 Pod IPPool과 natOutgoing, 워커 3대의 DNS 및 6방향 Service 응답을 확인했다. Kafka 선택 검사는 비활성으로 건너뛰었으며 Spark·S3·홈서버 통신 성공을 의미하지 않는다.
- 최종 결과는 control ok=20/changed=3/failed=0, 워커 각각 ok=6/changed=0/failed=0이다. 변경 3개는 검증용 namespace 생성·Pod/Service 배치·namespace 삭제이며 삭제 완료까지 확인했다. 서버 설치와 설정 변경은 없었다.
- 진단과 실행 로그는 Git 제외 srcs/aws/ansible/.local/kubelet-verify-fix/에 보관한다. Terraform·서버 설정·설치 플레이북을 재적용하지 않았으며 클러스터를 reset하거나 재부팅하지 않았다.

## 마스터 Docker 설치 추가 — 2026-11-08

- 사용자가 마스터에만 Docker 설치를 선택했다. 공통 역할에서 Docker 사전 검사를 수행하고 containerd 준비 후 Docker Engine·CLI·Buildx를 설치한다. 워커·Nginx·배스천에는 설치하지 않는다. kubelet CRI·클러스터 식별자·init/join 조건은 유지한다.
- Docker 공식 Ubuntu noble amd64 Packages에서 Engine·CLI `5:29.9.3-1~ubuntu.24.04~noble`, Buildx `0.38.1-1~ubuntu.24.04~noble`을 확인했다. Engine의 containerd.io 의존성은 >=2.1.5이며 기존 고정 버전 2.4.2가 이를 만족한다. 패키지를 설치·업그레이드하거나 기존 호스트를 재부팅한 결과는 아니다.
- 실제 Docker 사전 검사 assert와 apt 인자 표현식을 로컬 Ansible로 실행했다. 미설치와 동일 버전·동일 설정 재실행은 통과했고 다른 CLI 버전·충돌 runc·알 수 없는 daemon.json은 거부됐다.
- 공식 docker-ce 패키지의 SHA256을 Packages 메타데이터와 대조하고 설치 없이 추출했다. Docker 29.9.3의 `dockerd --validate`로 생성된 daemon.json의 systemd cgroup·ip-forward-no-drop·local 로그 옵션을 검사해 configuration OK를 확인했다. 추출본은 설치 경로에 없으므로 동일 패키지의 docker-proxy 경로를 검사 명령에 명시했다. daemon은 시작하지 않았다.
- 설치·검증 플레이북의 구문 검사를 통과했다. 실제 EC2 설치·ubuntu Docker 접근·scratch 이미지 빌드·사설 Hub login/push·Docker 추가 후 Pod 통신·재부팅 복구는 이번 로컬 검사로 증명하지 않는다. 실제 적용 후 verify-kubernetes.yml로 마스터 빌드와 기존 클러스터 검사를 실행해야 한다. Docker Hub 인증값은 코드에 넣지 않는다.
- 진단 자료는 Git 제외 `srcs/aws/ansible/.local/docker-install-*`에 보관한다. 변경 소스는 YAML이며 Python·PowerShell 소스는 수정하지 않았다.

## 참고 문서

- [Docker Ubuntu 설치](https://docs.docker.com/engine/install/ubuntu/), [Docker forwarding 정책](https://docs.docker.com/engine/network/packet-filtering-firewalls/), [Docker daemon 설정](https://docs.docker.com/reference/cli/dockerd/)

- [Kubernetes kubeadm 설치](https://kubernetes.io/docs/setup/production-environment/tools/kubeadm/install-kubeadm/), [v1beta4 설정](https://kubernetes.io/docs/reference/config-api/kubeadm-config.v1beta4/)
- [Kubernetes 릴리스](https://kubernetes.io/releases/), [Calico 지원 Kubernetes 버전](https://docs.tigera.io/calico/latest/getting-started/kubernetes/requirements)
- [Calico v3.33.0 매니페스트](https://raw.githubusercontent.com/projectcalico/calico/v3.33.0/manifests/calico.yaml), [Docker 공식 noble 패키지](https://download.docker.com/linux/ubuntu/dists/noble/pool/stable/amd64/)
