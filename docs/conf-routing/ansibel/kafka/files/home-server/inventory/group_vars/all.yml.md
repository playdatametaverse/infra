# home-server/inventory/group_vars/all.yml

홈서버 공통 SSH 접속 입력의 파일별 라우팅 문서다.

- 대응 소스: `srcs/ansible/home-server/inventory/group_vars/all.yml`
- [소스 파일](../../../../../../../../srcs/ansible/home-server/inventory/group_vars/all.yml) · [묶음 README](../../../../README.md) · [파일 지도](../../../../../../../ansinle/kafka-files.md)

## 역할

홈서버 공통 SSH 접속 입력.

## 입력·기본값

ansible_user=CHANGE_ME, ansible_port=27, 선택적 개인키 경로 안내.

## 처리와 연결

Windows 27에서 WSL 22로 전달되는 SSH에 사용할 Linux 계정을 지정한다.

## 확인할 조건

비밀번호는 저장하지 않는다. CHANGE_ME를 남기면 실행을 거부한다.

이 문서는 현재 파일의 동작을 설명하며 실제 서버 배포·장애 시험의 완료를 뜻하지 않는다.
