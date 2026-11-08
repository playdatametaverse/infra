# ansible/inventory/hosts.example.yml

[소스](../../../../../../srcs/aws/ansible/inventory/hosts.example.yml) · [AWS 목록](../../../README.md)

배스천 bastion-1, Nginx nginx-1, 컨트롤 control, worker-1~3의 예제 인벤토리다. bastion은 직접 접속하고 private_nodes 아래 nginx·kubernetes는 중계한다. kubernetes 아래 control_plane·workers를 둔다.

공통 입력은 ansible_user=ubuntu, ansible_port=27, WSL 개인키 경로다. ProxyCommand는 배스천의 ansible_host·ansible_user·ansible_port와 개인키 경로를 참조한다. 명령과 인수는 shell quote 필터로 감싸 중첩 SSH에서 공백을 보존한다. agent forwarding은 사용하지 않는다. bastion-1.private_ip는 워커가 Kafka TCP 중계로 접속할 사설 IP이며 Terraform nodes.bastion.private_ip에서 채운다.

hosts.local.yml로 복사해 Terraform inventory 출력의 실제 주소·포트를 넣는다. 자동 생성기는 없으며 원본의 과거 계정·키·서비스 그룹은 포함하지 않는다. [실행 안내](../../../../../../srcs/aws/ansible/README.md)를 따른다.
