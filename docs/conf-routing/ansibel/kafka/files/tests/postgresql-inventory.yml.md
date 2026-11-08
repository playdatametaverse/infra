# tests/postgresql-inventory.yml

PostgreSQL 로컬 테스트 인벤토리의 파일별 라우팅 문서다.

- 대응 소스: `srcs/ansible/tests/postgresql-inventory.yml`
- [소스 파일](../../../../../../srcs/ansible/tests/postgresql-inventory.yml) · [묶음 README](../../README.md)

## 역할

실제 서버와 분리된 주소·계정·그룹으로 계약 검사를 실행한다.

## 입력·기본값

postgresql3개, 별도 etcd3개, 별도 haproxy1개를 정의하며 모든 연결은 local이다. `contract_layout` 기본 split, `contract_profile` 기본 home, `contract_bind_host` 기본 0.0.0.0.

## 처리와 연결

contract_profile의 home은 내부 기본 포트와 외부 +5를 나누고 aws는 내부도 +5로 바꾼다. contract_layout이 colocated이면 etcd·HAProxy 역할 대상 그룹을 postgresql로 선택해 같은 인벤토리 호스트에 함께 배치한다. contract_bind_host는 DB·Patroni·etcd의 수신 주소에 함께 전달하여 특정 주소 수신도 검사할 수 있다. 테스트용 OS fact와 비밀값만 제공한다.

## 확인할 조건

10.230.0.x 등은 운영 배포 주소가 아니다. 테스트 비밀번호를 실제 서버에 사용하지 않는다.

## 현재 홈서버 반영 (2026-11-08)

실제 홈서버 변수의 vault 참조를 해석하기 위한 테스트 전용 관리자·복제 비밀번호를 추가했다. 실환경 인증값이 아니다.
