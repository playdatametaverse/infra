# ansible/roles/kubernetes/templates/kustomization.yml.j2

[소스](../../../../../../../../srcs/aws/ansible/roles/kubernetes/templates/kustomization.yml.j2) · [AWS 목록](../../../../../README.md)

고정 Calico 원본에 VXLAN Always/4794·IPIP/BGP 비활성·InternalIP 선택·MTU 1380·NFT backend를 패치한다. BIRD 검사 항목도 제거하며 Service·CRD/RBAC 등 원본 나머지 리소스는 유지한다.

[검증 범위](../../../../../../../aws/kubernetes-validation.md)는 로컬 검사이며 실제 AWS 설치·클러스터 통신 완료를 의미하지 않는다.
