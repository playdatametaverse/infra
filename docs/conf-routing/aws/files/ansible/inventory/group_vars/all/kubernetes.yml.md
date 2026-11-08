# ansible/inventory/group_vars/all/kubernetes.yml

[소스](../../../../../../../../srcs/aws/ansible/inventory/group_vars/all/kubernetes.yml) · [AWS 목록](../../../../../README.md)

고정 Kubernetes·containerd·Calico 버전/체크섬, Pod·Service·노드·제외 대역, API/kubelet/VXLAN 포트, MTU와 검증 이미지를 정의한다. API IP는 인벤토리의 컨트롤 노드 사설 IP를 참조한다. MTU 1380을 보수적으로 유지하며 배스천 Nginx가 TCP를 중계하므로 워커의 Calico 터널을 WireGuard 안에 중첩하지 않는다.

k8s_cri_tools_version=1.35.0-1.1은 런타임 검사 명령 crictl을 제공하는 cri-tools 패키지의 고정 버전이다. 공통 역할에서 기존 설치 버전을 확인하고 설치·hold한다.

k8s_docker_packages는 마스터 전용 Docker Engine·CLI 29.9.3 및 Buildx 0.38.1의 정확한 apt 버전을 정의한다. k8s_docker_user는 ubuntu이며 k8s_docker_daemon_config는 systemd cgroup·ip-forward-no-drop·크기 제한 local 로그를 설정한다. Kubernetes CRI 버전·설치 식별자는 변경하지 않는다.

[검증 범위](../../../../../../../aws/kubernetes-validation.md)는 로컬 검사·컨트롤 노드의 제한된 패키지 적용과 아직 완료하지 않은 전체 클러스터 설치를 구분한다.
