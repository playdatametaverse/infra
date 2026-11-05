# home-server/ansible.cfg

홈서버 전용 실행 설정의 파일별 라우팅 문서다.

- 대응 소스: `srcs/ansible/home-server/ansible.cfg`
- [소스 파일](../../../../../../srcs/ansible/home-server/ansible.cfg) · [묶음 README](../../README.md) · [파일 지도](../../../../../ansinle/kafka-files.md)

## 역할

홈서버 전용 실행 설정.

## 입력·기본값

inventory=inventory/hosts.yml, roles_path=../roles, Python=/usr/bin/python3.

## 처리와 연결

홈서버 인벤토리와 상위 공통 역할을 묶고 SSH pipelining을 사용한다.

## 확인할 조건

이 폴더만 복사하면 공통 roles가 빠진다. ANSIBLE_CONFIG를 명시해 실행한다.

이 문서는 현재 파일의 동작을 설명하며 실제 서버 배포·장애 시험의 완료를 뜻하지 않는다.
