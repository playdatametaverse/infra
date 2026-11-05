# roles/haproxy/tasks/configure.yml

HAProxy 설정 생성의 파일별 라우팅 문서다.

- 대응 소스: `srcs/ansible/roles/haproxy/tasks/configure.yml`
- [소스 파일](../../../../../../../../srcs/ansible/roles/haproxy/tasks/configure.yml) · [묶음 README](../../../../README.md)

## 역할

PostgreSQL 역할 라우팅과 전용 systemd unit을 생성한다.

## 입력·기본값

준비한 HAProxy 바이너리, 읽기·쓰기 수신과 PostgreSQL·Patroni 광고 주소, 두 템플릿.

## 처리와 연결

템플릿 변경을 미리 계산하고 reload-required·restart-required를 실제 설정 변경 전에 기록한다. managed.json을 보존하고, haproxy -c 검사를 통과한 설정과 unit을 배치한다.

## 확인할 조건

중단 후 재실행해도 변경 적용이 필요하다는 기록을 유지한다. 서비스 적용은 여기서 수행하지 않으며, 후속 serial 1의 service 작업이 담당한다.
