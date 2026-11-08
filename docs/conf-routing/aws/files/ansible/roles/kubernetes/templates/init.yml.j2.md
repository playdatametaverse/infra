# ansible/roles/kubernetes/templates/init.yml.j2

[소스](../../../../../../../../srcs/aws/ansible/roles/kubernetes/templates/init.yml.j2) · [AWS 목록](../../../../../README.md)

kubeadm v1beta4 Init/Cluster 및 Kubelet/KubeProxy 설정을 출력한다. API 6448, 인증 kubelet 10255/readOnlyPort=0, 스왑 금지·systemd cgroup·사설 IP, 기본 내부 포트와 loopback proxy 상태 포트를 사용한다.

[검증 범위](../../../../../../../aws/kubernetes-validation.md)는 로컬 검사이며 실제 AWS 설치·클러스터 통신 완료를 의미하지 않는다.
