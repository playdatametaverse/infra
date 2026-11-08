# ansible/roles/kubernetes/tasks/worker.yml

[소스](../../../../../../../../srcs/aws/ansible/roles/kubernetes/tasks/worker.yml) · [AWS 목록](../../../../../README.md)

기존 kubelet.conf가 없는 워커에만 15분 토큰과 CA 핀을 사용해 join한다. VPC IP·노드 이름을 지정하고 no_log로 처리하며 always에서 파일 삭제와 토큰 폐기를 수행한다.

[검증 범위](../../../../../../../aws/kubernetes-validation.md)는 로컬 검사이며 실제 AWS 설치·클러스터 통신 완료를 의미하지 않는다.
