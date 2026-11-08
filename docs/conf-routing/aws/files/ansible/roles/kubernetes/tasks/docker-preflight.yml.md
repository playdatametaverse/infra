# ansible/roles/kubernetes/tasks/docker-preflight.yml

[소스](../../../../../../../../srcs/aws/ansible/roles/kubernetes/tasks/docker-preflight.yml) · [AWS 목록](../../../../../README.md)

마스터에서 호스트 변경 전에 Docker Engine·CLI·Buildx의 고정 버전, ubuntu 사용자 존재와 충돌 패키지를 검사한다. 기존 daemon.json이 계획된 내용과 다르면 덮어쓰지 않고 중단한다. 구성 파일 원문은 로그에 노출하지 않는다. 패키지 삭제·업그레이드·서비스 시작은 하지 않는다.

[검증 기록](../../../../../../../aws/kubernetes-validation.md)의 로컬 검사와 실제 서버 설치 여부를 구분한다.
