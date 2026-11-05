# aws/README.md

AWS DB 실행 안내의 파일별 라우팅 문서다.

- 대응 소스: `srcs/ansible/aws/README.md`
- [소스 파일](../../../../../../srcs/ansible/aws/README.md) · [묶음 README](../../README.md)

## 역할

홈서버와 독립된 AWS PostgreSQL 구성의 입력·포트·실행법을 설명한다.

## 입력·기본값

실제 EC2 사설 IP, SSH 27 연결 경로, DB 비밀번호, 복제·클라이언트 CIDR.

## 처리와 연결

별도 inventory와 공통 roles/playbooks 재사용, 직접 +5 포트 수신, 구축·조회 명령과 제한을 안내한다. 같은 인벤토리 호스트에는 내부 주소와 실제 AWS 수신 포트를, 다른 호스트에는 광고 주소를 사용하며 서비스 분리 배치와 HAProxy 외부 SQL 검사 위임을 설명한다.

## 확인할 조건

EC2·보안 그룹·Bastion·SSH 포트 변경·Spark·Kubernetes를 생성하는 코드가 아니다.
