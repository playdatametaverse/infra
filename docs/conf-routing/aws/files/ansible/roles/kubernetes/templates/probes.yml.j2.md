# ansible/roles/kubernetes/templates/probes.yml.j2

[소스](../../../../../../../../srcs/aws/ansible/roles/kubernetes/templates/probes.yml.j2) · [AWS 목록](../../../../../README.md)

검증 전용 namespace에 각 워커 고정 HTTP Pod와 Service를 만든다. 비루트·토큰 미마운트·작은 리소스 제한을 적용하며 Pod 응답 본문으로 실제 목적지 워커를 확인한다.

[검증 범위](../../../../../../../aws/kubernetes-validation.md)는 로컬 검사이며 실제 AWS 설치·클러스터 통신 완료를 의미하지 않는다.
