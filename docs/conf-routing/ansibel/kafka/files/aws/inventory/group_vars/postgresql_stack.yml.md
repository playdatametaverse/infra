# aws/inventory/group_vars/postgresql_stack.yml

AWS DB 환경값의 파일별 라우팅 문서다.

- 대응 소스: `srcs/ansible/aws/inventory/group_vars/postgresql_stack.yml`
- [소스 파일](../../../../../../../../srcs/ansible/aws/inventory/group_vars/postgresql_stack.yml) · [묶음 README](../../../../README.md)

## 역할

AWS Ubuntu가 서비스 자체의 +5 포트에서 수신하도록 지정한다.

## 입력·기본값

PostgreSQL5437, Patroni8013, etcd2384·2385, HAProxy5005·5006. 클러스터 이름 aws-postgresql.

## 처리와 연결

수신 포트와 광고 포트를 일치시키고 ansible_host를 광고한다. 비밀번호는 vault 변수, 허용 CIDR은 빈 목록이다.

## 확인할 조건

홈서버와 독립된 클러스터 범위를 사용한다. 실제 복제 CIDR·비밀번호를 입력해야 하며 Windows 포트 프록시는 사용하지 않는다.
