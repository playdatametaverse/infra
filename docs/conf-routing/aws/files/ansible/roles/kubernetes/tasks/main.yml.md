# ansible/roles/kubernetes/tasks/main.yml

[소스](../../../../../../../../srcs/aws/ansible/roles/kubernetes/tasks/main.yml) · [AWS 목록](../../../../../README.md)

전체 노드·OS·버전·대역을 검사하고 기존 클러스터의 불변 입력을 비교한다. 스왑·커널·sysctl·서명 저장소·고정 패키지/hold·containerd cgroup·kubelet 자동 시작을 준비하고 CRI RuntimeReady를 확인한 뒤 설치 식별자를 보존한다. 임의 reset/upgrade는 하지 않는다.

마스터만 docker-preflight.yml을 호출해 Docker 버전·기존 설정을 먼저 검사한다. containerd CRI 준비 후 docker.yml로 Docker Engine·CLI·Buildx를 설치한다. 워커에는 해당 task를 호출하지 않는다. 마스터에 이미 설치된 docker-ce는 무조건 거부하지 않고 고정 버전 검사를 적용한다.

crictl 검사 전에 cri-tools를 k8s_cri_tools_version의 고정 버전으로 명시적으로 설치하고 hold한다. 기존 cri-tools의 다른 버전은 자동 업그레이드하지 않고 사전 검사에서 거부한다. kubeadm 패키지의 간접 의존성 설치를 가정하지 않는다.

스왑 유닛 탐색은 systemctl list-unit-files 전체 조회 결과를 k8s_unit_files로 받아 이름이 .swap으로 끝나는 행만 선택한다. 해당 유닛이 없는 정상 상태에서 --type=swap의 종료 코드 1로 중단되던 문제를 피하며 조회 자체의 오류는 무시하지 않는다. fstab 수정·발견된 유닛 mask·활성 swapoff·kubelet failSwapOn=true는 유지한다.

[검증 범위](../../../../../../../aws/kubernetes-validation.md)는 로컬 설정 검사와 실제 EC2의 스왑 조회를 구분하며, 전체 Kubernetes 설치·클러스터 통신 완료를 의미하지 않는다.
