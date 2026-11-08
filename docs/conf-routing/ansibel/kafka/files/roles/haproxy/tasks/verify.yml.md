# roles/haproxy/tasks/verify.yml

HAProxy 조회 검증의 파일별 라우팅 문서다.

- 대응 소스: `srcs/ansible/roles/haproxy/tasks/verify.yml`
- [소스 파일](../../../../../../../../srcs/ansible/roles/haproxy/tasks/verify.yml) · [묶음 README](../../../../README.md)

## 역할

서비스 실행, 현재 설정 문법, 읽기·쓰기 수신 포트를 변경 없이 확인한다.

## 입력·기본값

이미 설치한 서비스·바이너리·설정 파일, 수신 주소·포트와 대기 제한시간.

## 처리와 연결

systemctl is-active → haproxy -c → 두 수신 포트 wait_for.

## 확인할 조건

설치·설정 변경·reload·restart를 하지 않는다. SQL의 쓰기 가능·읽기 전용 여부는 PostgreSQL 통합 검증에서 확인한다.
