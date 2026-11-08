# ansible/verify-kubernetes.yml

[소스](../../../../../srcs/aws/ansible/verify-kubernetes.yml) · [AWS 목록](../../README.md)

서비스·스왑·kubelet·정확한 4노드 주소/버전·Ready·네트워크 시스템 Pod를 검사한다. 실제 Calico IPPool이 단일 프로젝트 Pod CIDR이며 natOutgoing 활성인지 확인한다. 실행별 임시 namespace에서 DNS·6방향 워커 간 Service 응답을 검사한다. kafka_verify_home=true이면 각 워커 Pod에서 각 중계 포트로 Kafka ApiVersions v0 응답의 correlation ID·오류 코드를 검사한다. Metadata 광고 주소·실제 소비·S3는 검사하지 않는다. always에서 해당 실행 namespace만 제거한다.

마스터에서는 Docker 서비스·ubuntu의 daemon 접근·29.9.3 버전·systemd cgroup·Buildx·daemon.json도 검사한다. 고유 임시 디렉터리에서 FROM scratch 이미지를 네트워크 없이 빌드하고 always에서 그 이미지와 디렉터리만 정리한다. Docker Hub 로그인·push나 전체 이미지 prune을 수행하지 않는다. 워커는 Docker 검사를 건너뛴다.

저장된 kubelet 설정에서 readOnlyPort가 생략되면 v1beta1 기본값 0(비활성)으로 검사한다. 명시적인 0 이외의 포트는 거부하며 익명 인증·Webhook 권한·스왑·인증 포트 검사를 유지한다. 0은 kubeadm 직렬화에서 생략될 수 있으므로 키 부재 자체를 오류로 처리하지 않는다.

[Kubernetes 검증 기록](../../../../aws/kubernetes-validation.md)에 실제 AWS 설치·통신 검사 범위를 기록한다. 홈서버 Kafka는 선택 검사이며 실제 소비·S3는 별도 검증이 필요하다.
