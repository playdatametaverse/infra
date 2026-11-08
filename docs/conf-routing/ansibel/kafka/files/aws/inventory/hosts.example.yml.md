# aws/inventory/hosts.example.yml

AWS DB 대상 예제의 파일별 라우팅 문서다.

- 대응 소스: `srcs/ansible/aws/inventory/hosts.example.yml`
- [소스 파일](../../../../../../../srcs/ansible/aws/inventory/hosts.example.yml) · [묶음 README](../../../README.md)

## 역할

실제 배포 대상이 들어갈 서비스별 그룹을 제공한다.

## 입력·기본값

aws-pg-1·2·3의 주소 CHANGE_ME, ansible_user ubuntu, ansible_port27.

## 처리와 연결

postgresql_stack 아래 postgresql·etcd·haproxy에 같은 세 노드를 배정한다.

## 확인할 조건

실제 사설 주소로 교체해야 한다. 각 그룹을 다른 노드에 둘 수 있으며 SSH 접속 경로와 보안 그룹은 별도로 준비한다.
