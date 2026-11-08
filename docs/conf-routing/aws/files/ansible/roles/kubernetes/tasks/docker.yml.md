# ansible/roles/kubernetes/tasks/docker.yml

[소스](../../../../../../../../srcs/aws/ansible/roles/kubernetes/tasks/docker.yml) · [AWS 목록](../../../../../README.md)

공통 역할이 준비한 Docker 서명 저장소·containerd CRI를 사용해 마스터에만 Docker Engine·CLI·Buildx를 설치하고 hold한다. 설치 중 자동 시작을 막고 dockerd 파서로 daemon.json을 검증한 뒤 자동 시작한다. systemd cgroup·ip-forward-no-drop·local 로그 크기 제한을 설정한다.

ubuntu의 기존 그룹을 보존하며 docker 그룹을 추가하고 변경 시 SSH 연결을 갱신한다. ubuntu의 Docker 접근·서버 버전·Buildx와 기존 Kubernetes CRI RuntimeReady를 확인한다. 워커 설치, kubelet CRI 변경, Docker Hub 로그인·토큰 저장, 이미지 빌드·업로드는 수행하지 않는다.

[검증 기록](../../../../../../../aws/kubernetes-validation.md)의 로컬 검사와 실제 EC2 적용 여부를 구분한다.
