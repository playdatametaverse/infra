# roles/haproxy/defaults/main.yml

HAProxy 설치·연결·상태 검사 기본값의 파일별 라우팅 문서다.

- 대응 소스: `srcs/ansible/roles/haproxy/defaults/main.yml`
- [소스 파일](../../../../../../../../srcs/ansible/roles/haproxy/defaults/main.yml) · [묶음 README](../../../../README.md)

## 역할

PostgreSQL 전용 HAProxy 3.2 LTS의 변경 가능한 기본값을 제공한다. HAProxy 3.2.26 [공식 배포 파일](https://www.haproxy.org/download/3.2/src/)과 [SHA256](https://www.haproxy.org/download/3.2/src/haproxy-3.2.26.tar.gz.sha256)을 고정한다.

## 입력·기본값

전용 서비스는 haproxy-postgresql, 설정은 /etc/haproxy-postgresql/haproxy.cfg, 바이너리는 /opt/haproxy-3.2.26/sbin/haproxy다. 빌드 병렬 수는 2이며 변경할 수 있다. 기본 수신 포트는 5000·5001, 상태 검사 주기는 2s, fall 3, rise 2다.

## 처리와 연결

connect 10s, client/server 1m는 [HAProxy 공식 기본 구성 예제](https://www.haproxy.com/blog/the-four-essential-sections-of-an-haproxy-configuration)에서 선택한 시작값이다. 프로그램의 내장 기본값이나 부하에 맞춘 성능 산정값이 아니다. TCP client/server timeout은 같은 값으로 유지한다.

## 확인할 조건

환경 인벤토리에서 포트·주소·시간값을 덮어쓴다. 공통 기본 프로필에서는 7일 timeout·TCP keepalive·기존 연결 강제 종료와 통계 포트를 구성하지 않는다. 운영 중 바이너리 경로·버전 변경은 일반 재실행으로 처리하지 않는다.

## 현재 홈서버 반영 (2026-11-08)

`haproxy_cdc_profile` 기본값은 false다. true인 홈서버에서만 통계·7일 timeout·TCP keepalive·역할 검사 실패 시 기존 연결 종료를 추가한다. AWS 기본값은 유지한다.
