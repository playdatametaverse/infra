# ansible.cfg

기존 루트 경로의 Ansible 실행 설정의 파일별 라우팅 문서다.

- 대응 소스: `srcs/ansible/ansible.cfg`
- [소스 파일](../../../../../srcs/ansible/ansible.cfg) · [묶음 README](../README.md) · [파일 지도](../../../../ansinle/kafka-files.md)

## 역할

기존 루트 경로의 Ansible 실행 설정.

## 입력·기본값

inventory=home-server/inventory/hosts.yml, roles_path=roles, 대상 Python=/usr/bin/python3.

## 처리와 연결

루트에서 실행할 때 홈서버 목록과 공통 역할을 사용하며 SSH pipelining을 켠다.

## 확인할 조건

WSL /mnt/c에서는 ANSIBLE_CONFIG를 명시한다. SSH 사용자·키·권한은 별도 입력이다.

이 문서는 현재 파일의 동작을 설명하며 실제 서버 배포·장애 시험의 완료를 뜻하지 않는다.
