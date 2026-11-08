# roles/haproxy/templates/haproxy.service.j2

HAProxy systemd 템플릿의 파일별 라우팅 문서다.

- 대응 소스: `srcs/ansible/roles/haproxy/templates/haproxy.service.j2`
- [소스 파일](../../../../../../../../srcs/ansible/roles/haproxy/templates/haproxy.service.j2) · [묶음 README](../../../../README.md)

## 역할

전용 사용자·서비스 이름으로 PostgreSQL용 HAProxy를 실행한다.

## 입력·기본값

haproxy 사용자·그룹, haproxy-postgresql 서비스 이름, 고정 바이너리·설정 파일 경로.

## 처리와 연결

시작 전에 설정을 검사하고 master-worker·foreground 모드로 실행한다. reload는 설정 검사 후 master에 SIGUSR2를 보내 새 구성을 읽는다. 서비스별 runtime 디렉터리에 PID 파일을 둔다.

## 확인할 조건

HAProxy 프로세스 실패 시 systemd가 재기동한다. PostgreSQL과 Patroni 서비스의 시작·종료·재시작을 직접 요청하지 않는다. systemd 설치·reload의 실제 동작은 대상 환경 검증이 필요하다.
