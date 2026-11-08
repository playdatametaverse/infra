# home-server/README.md

홈서버 실행 안내의 파일별 라우팅 문서다.

- 대응 소스: `srcs/ansible/home-server/README.md`
- [소스 파일](../../../../../../srcs/ansible/home-server/README.md) · [묶음 README](../../README.md)

## 역할

Windows LAN 주소와 WSL 수신 주소를 분리한 홈서버 구축·검증 안내다.

## 입력·기본값

실제 WSL SSH 계정, 포트 전달, Kafka 환경값, DB 비밀번호·허용 CIDR. 복제 CIDR은 노드별 host_vars의 관측한 /32를 사용하고 클라이언트 CIDR의 빈 목록은 유지한다.

## 처리와 연결

Kafka·PostgreSQL 개별 실행, Kafka 다음 PostgreSQL을 호출하는 site, 조회 검증과 게임 서버 TCP 검사를 설명한다. Windows 5437 → WSL 5432의 노드 간 6방향 TCP 관측과 host_vars가 그룹의 빈 복제 목록을 덮어쓰는 관계를 안내한다. 같은 호스트 내부 접속과 다른 호스트의 Windows 광고 접속을 구분하고, etcd 목록·manifest 보존, Patroni use_proxies와 자기 리더 API, HAProxy의 수신 범위에 맞춘 SQL 검사를 설명한다.

## 확인할 조건

앱 설정과 Windows 포트 프록시를 변경하지 않는다. 데이터는 WSL Linux 파일시스템에 저장한다. WSL 네트워크 변경 시 허용 출발지를 다시 관측해야 하며 TCP 경로 확인을 DB 배포 완료로 해석하지 않는다.

## 현재 홈서버 반영 (2026-11-08)

2026-11-08 관측을 반영한다. DB 노드의 loopback HAProxy를 같은 노드에서 검증하며, 외부 게임 서버 접속 검사는 별도 경로 없이는 중단한다. 기존 pg-slotsync 서비스와 Patroni hook을 재현하고 실제 앱 DB·논리 슬롯 부재, 재배포 미실행을 명시한다.
