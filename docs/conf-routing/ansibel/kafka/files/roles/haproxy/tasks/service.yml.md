# roles/haproxy/tasks/service.yml

HAProxy 순차 적용의 파일별 라우팅 문서다.

- 대응 소스: `srcs/ansible/roles/haproxy/tasks/service.yml`
- [소스 파일](../../../../../../../../srcs/ansible/roles/haproxy/tasks/service.yml) · [묶음 README](../../../../README.md)

## 역할

준비한 HAProxy 설정을 한 노드씩 적용한다.

## 입력·기본값

serial 1인 play, 적용 대기 기록, HAProxy 바이너리·설정 파일·수신 포트.

## 처리와 연결

대기 기록을 읽고 haproxy -c를 수행한다. unit 변경이면 restart, 설정 변경만 있으면 reload, 변경이 없으면 started를 한 번의 systemd 작업으로 처리한다. unit 변경 시에만 daemon_reload를 요청한다. 두 수신 포트가 응답하면 대기 기록을 삭제한다.

## 확인할 조건

PostgreSQL을 재시작하지 않는다. 포트 응답 검사는 실제 Primary·Replica SQL 연결 검증을 대신하지 않으며, 전체 검증이 그 결과를 별도로 확인해야 한다.
