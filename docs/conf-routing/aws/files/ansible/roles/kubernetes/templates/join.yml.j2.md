# ansible/roles/kubernetes/templates/join.yml.j2

[소스](../../../../../../../../srcs/aws/ansible/roles/kubernetes/templates/join.yml.j2) · [AWS 목록](../../../../../README.md)

kubeadm JoinConfiguration에 일회성 토큰·CA 해시·API endpoint·인벤토리 노드 이름·VPC IP·containerd socket을 출력한다. 서버의 0600 임시 파일로만 쓰고 가입 뒤 제거한다.

[검증 범위](../../../../../../../aws/kubernetes-validation.md)는 로컬 검사이며 실제 AWS 설치·클러스터 통신 완료를 의미하지 않는다.
