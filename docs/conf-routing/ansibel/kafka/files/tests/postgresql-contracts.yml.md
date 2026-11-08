# tests/postgresql-contracts.yml

PostgreSQL 로컬 계약 검사의 파일별 라우팅 문서다.

- 대응 소스: `srcs/ansible/tests/postgresql-contracts.yml`
- [소스 파일](../../../../../../srcs/ansible/tests/postgresql-contracts.yml) · [묶음 README](../../README.md)

## 역할

서비스 그룹의 분리·동일 호스트 배치에서 입력과 내부/광고 접속 경로를 올바르게 생성하는지 확인한다.

## 입력·기본값

postgresql-inventory.yml의 local 연결, 합성 OS fact, 테스트 전용 비밀번호와 CIDR.

## 처리와 연결

PostgreSQL·Patroni·etcd 입력 검사 후 etcd prepare → Patroni prepare → HAProxy 입력 검사 순서로 진행한다. etcd의 조회 목록은 자기 로컬·다른 멤버 광고 주소이고, manifest·생성 설정의 광고값은 보존되는지 확인한다.

Patroni의 로컬 SQL·REST 주소와 실제 수신 포트, 같은 호스트의 etcd를 로컬로 연결하는 목록과 DCS 사전 조회 주소, use_proxies, 광고 connect_address·복제 정책·인증 범위를 대조한다. 전체 수신이면 127.0.0.1, 특정 수신이면 지정한 주소를 사용하는지 검사한다. HAProxy의 각 DB backend가 같은 인벤토리 호스트에서만 로컬 DB·Patroni 주소를 사용하고 다른 호스트에는 광고 주소를 사용하는지 읽기·쓰기 양쪽에서 확인한다. Primary/Replica 검사와 추가 튜닝 제외도 유지한다.

## 확인할 조건

실제 패키지 설치·SSH 서버 접속·클러스터 기동을 하지 않는다. 템플릿 검사가 실제 장애 전환 성공을 증명하지 않는다.

## 현재 홈서버 반영 (2026-11-08)

기존 분리·동일 배치 및 AWS 계약을 유지한다. `contract_live_home: true`로 실제 홈서버 변수를 불러와 HBA, callback/before_stop, 슬롯 동기화 DCS, HAProxy 통계·긴 연결 설정을 검사한다. 테스트용 CIDR·비밀번호를 사용하며 `contract_haproxy_binary` 지정 시 임시 설정을 렌더링해 HAProxy -c로 검사한다. 서비스 설치·DB 접속은 하지 않는다.
