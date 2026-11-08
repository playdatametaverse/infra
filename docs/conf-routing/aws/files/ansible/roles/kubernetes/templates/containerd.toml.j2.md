# ansible/roles/kubernetes/templates/containerd.toml.j2

[소스](../../../../../../../../srcs/aws/ansible/roles/kubernetes/templates/containerd.toml.j2) · [AWS 목록](../../../../../README.md)

containerd 2.4의 version=4, CRI pause 3.10.1, runc SystemdCgroup=true, CNI 바이너리·설정 경로를 지정한다. config dump로 문법을 검사한 뒤 배치한다. containerd 2.4는 기본 conf.d/*.toml을 추가 로딩하므로 설치 task에서 해당 파일이 있으면 거부한다.

[검증 범위](../../../../../../../aws/kubernetes-validation.md)는 로컬 검사이며 실제 AWS 설치·클러스터 통신 완료를 의미하지 않는다.
