# roles/haproxy/tasks/main.yml

HAProxy 단독 구축 연결의 파일별 라우팅 문서다.

- 대응 소스: `srcs/ansible/roles/haproxy/tasks/main.yml`
- [소스 파일](../../../../../../../../srcs/ansible/roles/haproxy/tasks/main.yml) · [묶음 README](../../../../README.md)

## 역할

입력과 기존 상태 검사부터 설치·설정·서비스 적용·검증까지 연결한다.

## 입력·기본값

HAProxy 기본값, 환경별 주소·포트, Ubuntu 24.04 amd64·systemd 팩트와 serial 1인 play.

## 처리와 연결

순차 실행 조건 → validate → inspect → install → configure → service → verify.

## 확인할 조건

상위 클러스터 실행 파일은 이미 완료한 검사를 반복하지 않도록 각 작업을 직접 연결할 수 있다. main 단독 호출은 serial 1을 요구하며 원격 팩트 수집은 호출하는 play가 담당한다.
