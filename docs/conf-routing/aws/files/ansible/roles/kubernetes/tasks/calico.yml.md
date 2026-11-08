# ansible/roles/kubernetes/tasks/calico.yml

[소스](../../../../../../../../srcs/aws/ansible/roles/kubernetes/tasks/calico.yml) · [AWS 목록](../../../../../README.md)

SHA256 고정 원본을 받고 Kustomize로 VXLAN 설정을 먼저 결합한다. server-side diff에 차이가 있을 때만 강제 충돌 덮어쓰기 없이 apply하고 Calico/CoreDNS 및 4노드 Ready를 기다린다.

[검증 범위](../../../../../../../aws/kubernetes-validation.md)는 로컬 검사이며 실제 AWS 설치·클러스터 통신 완료를 의미하지 않는다.
