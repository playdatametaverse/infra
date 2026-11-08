# playbooks/postgresql.yml

PostgreSQL 공통 구축의 파일별 라우팅 문서다.

- 대응 소스: `srcs/ansible/playbooks/postgresql.yml`
- [소스 파일](../../../../../../srcs/ansible/playbooks/postgresql.yml) · [묶음 README](../../README.md)

## 역할

홈서버·AWS가 공유하는 전체 DB 구축 순서를 제공한다.

## 입력·기본값

환경별 인벤토리·비밀번호·허용 주소·서비스 수신/광고 포트.

## 처리와 연결

check-mode 거부 → 사전 검사 → etcd 설치·시작·기록 및 순차 적용 → DCS 점검·PostgreSQL/Patroni 설치·기동 → 실제 DB 식별자의 완료 기록 → 상태 확인·동적 설정 적용 → 변경 방향에 맞춘 두 역할 단계의 순차 재시작 → DB 검증 → HAProxy 준비·순차 적용 → 전체 조회 검증.

dynamic 작업이 실제 SQL 한도의 감소를 확인하면 primary 다음 replica, 그 외에는 replica 다음 primary를 처리한다. 각 단계는 serial1이며 pending_restart가 있는 현재 역할의 노드만 재시작한다.

## 확인할 조건

구축 --check와 일부 노드만의 실행은 지원하지 않는다. 자동 데이터 삭제·마이그레이션·강제 승격을 하지 않으며 Primary 재시작의 연결 단절 가능성이 있다.
