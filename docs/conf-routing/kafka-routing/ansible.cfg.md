# ansible.cfg

Ansible 실행 설정의 파일별 라우팅 문서다.

- 대응 소스: `srcs/ansible/ansible.cfg`
- [원본 파일](../../../srcs/ansible/ansible.cfg) · [전체 파일 지도](../kafka-files.md)

## 역할

기본 인벤토리와 역할 탐색·Python·SSH 연결 설정을 지정한다.

## 입력·기본값

기본 인벤토리 `inventory/hosts.local.yml`, 역할 경로 `roles`, 대상 Python `/usr/bin/python3`, `retry_files_enabled=False`, SSH `pipelining=True`다.

## 처리와 연결

예시 검사에서는 `-i inventory/hosts.example.yml`로 인벤토리를 덮어쓴다. WSL `/mnt/c`에서는 README처럼 `ANSIBLE_CONFIG`를 명시한다.

## 확인할 조건

AWS Bastion·프록시 설정은 없다. 대상 Python 존재 여부와 SSH·sudo 권한은 별도 준비한다.

이 문서는 파일 내용을 기준으로 작성했다. 실제 설치·운영 성공 여부는 [검증 기록](../kafka-validation.md)의 범위와 구분한다.

