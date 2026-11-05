# aws/ansible.cfg

AWS 실행 설정의 파일별 라우팅 문서다.

- 대응 소스: `srcs/ansible/aws/ansible.cfg`
- [소스 파일](../../../../../../srcs/ansible/aws/ansible.cfg) · [묶음 README](../../README.md)

## 역할

AWS 폴더의 기본 인벤토리와 공통 역할 검색 경로를 지정한다.

## 입력·기본값

inventory/hosts.example.yml, ../roles, /usr/bin/python3.

## 처리와 연결

retry 파일 생성을 끄고 SSH pipelining을 사용한다.

## 확인할 조건

/mnt/c에서 설정 자동 탐색이 생략될 수 있어 README 명령은 ANSIBLE_CONFIG를 명시한다. 호스트 키 검증을 끄지 않는다.
