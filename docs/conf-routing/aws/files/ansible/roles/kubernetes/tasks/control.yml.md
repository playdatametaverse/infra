# ansible/roles/kubernetes/tasks/control.yml

[소스](../../../../../../../../srcs/aws/ansible/roles/kubernetes/tasks/control.yml) · [AWS 목록](../../../../../README.md)

kubeadm 설정을 렌더링·검사하고 admin.conf가 없을 때 먼저 필수 이미지를 다운로드한다. 이 단계는 가입 토큰을 만들지 않으며 이미지 저장소의 403 등 실제 오류를 표시한다. 성공하면 init을 실행하고, init의 토큰 출력은 계속 숨기며 인증된 API readyz를 기다린다. 기존 admin.conf가 있으면 다운로드와 init 모두 건너뛴다. 부분 초기화 실패를 자동 reset하지 않는다.

[검증 기록](../../../../../../../aws/kubernetes-validation.md)에는 로컬 검사와 실제 배포 중 확인한 이미지 다운로드 실패를 구분한다. 클러스터 설치·통신 완료를 의미하지 않는다.
