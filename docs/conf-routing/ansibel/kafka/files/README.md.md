# README.md

통합 실행 안내의 파일별 라우팅 문서다.

- 대응 소스: `srcs/ansible/README.md`
- [소스 파일](../../../../../srcs/ansible/README.md) · [묶음 README](../README.md)

## 역할

홈서버 Kafka와 홈서버·AWS PostgreSQL 구현의 범위와 실행 조건을 설명한다.

## 입력·기본값

환경별 인벤토리, 공통 역할·playbook, 관리자용 requirements.txt.

## 처리와 연결

실행 위치·환경별 포트·보안·PostgreSQL 기본값·Kafka 상태 보존·정적 검증 명령·원자료 출처를 연결한다. PostgreSQL 스택의 같은 호스트 내부 접속과 다른 호스트 광고 접속, etcd 목록 보존과 HAProxy 외부 검증의 구분을 설명한다. 계약 검사에는 홈서버·AWS의 분리·동일 호스트 배치 명령을 제공한다.

## 확인할 조건

대상 서버 배포 완료 기록이 아니다. Kafka Connect·실제 CDC·운영 서비스와 AWS 리소스 생성은 포함하지 않는다.

## 현재 홈서버 반영 (2026-11-08)

2026-11-08 실제 홈서버 조회 결과와 코드 반영 범위를 구분한다. 홈서버 슬롯 동기화 서비스·콜백·종료 훅, loopback HAProxy와 같은 노드의 SQL 검증을 설명한다. AWS 기본 프로필에는 이 기능을 자동 활성화하지 않는다.

같은 날 18:49 KST 재조회에서 확인한 홈서버 `max_connections: 200`과 공통/AWS 기본 100을 구분한다. 실제 설정 대조와 한계는 `docs/ansinle/postgresql-validation.md`에 기록한다.
