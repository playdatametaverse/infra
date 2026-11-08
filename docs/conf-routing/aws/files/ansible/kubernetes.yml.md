# ansible/kubernetes.yml

[소스](../../../../../srcs/aws/ansible/kubernetes.yml) · [AWS 목록](../../README.md)

preflight 후 노드 공통 준비를 한 대씩 실행한다. 공통 준비에는 마스터 전용 Docker 설치가 포함되며 이어 단일 마스터 init → 워커별 join → Calico 설치를 연결한다. 전체 4노드 실행이며 HAProxy·홈서버·Spark는 호출하지 않는다.

[검증 범위](../../../../aws/kubernetes-validation.md)는 로컬 검사이며 실제 AWS 설치·클러스터 통신 완료를 의미하지 않는다.
