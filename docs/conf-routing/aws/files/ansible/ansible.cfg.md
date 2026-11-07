# ansible/ansible.cfg

[소스](../../../../../srcs/aws/ansible/ansible.cfg) · [AWS 목록](../../README.md)

AWS Ansible 폴더에서 실행할 때 기본 인벤토리 inventory/hosts.local.yml, 역할 roles, Python /usr/bin/python3를 사용한다. SSH 연결 재사용·pipelining을 설정하고 호스트 키 변경을 거부한다. 최초 키는 accept-new로 등록한다. IdentitiesOnly는 지정 키만 사용하도록 한다.

WSL /mnt/c에서는 쓰기 권한에 따른 자동 탐색 생략이 발생할 수 있으므로 실행 안내대로 ANSIBLE_CONFIG에 이 파일을 명시한다. 이 설정 자체는 서버를 변경하지 않는다. 기존 역할의 배포 진입점은 없으며 preflight.yml에서 접속 점검만 가능하다. [재사용 검토](../../../../aws/ansible-reuse.md)를 따른다.
