# home-server/kafka.yml

홈서버 Kafka 구축과 순차 적용의 파일별 라우팅 문서다.

- 대응 소스: `srcs/ansible/home-server/kafka.yml`
- [소스 파일](../../../../../../srcs/ansible/home-server/kafka.yml) · [묶음 README](../../README.md) · [파일 지도](../../../../../ansinle/kafka-files.md)

## 역할

홈서버 Kafka 구축과 순차 적용.

## 입력·기본값

kafka 그룹 전체, 관리자 권한, 공통 java·kafka 역할.

## 처리와 연결

접속 전 validate → 팩트 조회 → Java prepare(always) → Kafka prepare-runtime → inspect → Java install → Kafka provision → serial 1 적용 → verify-kafka.yml 순서다. 입력 준비와 기존 데이터 검사를 마친 뒤 내부 설치 작업을 연결해 같은 검사를 반복하지 않는다.

## 확인할 조건

부분 --limit와 구축 --check는 거부한다. 설정이나 데이터를 변경할 수 있는 실제 배포 진입점이다.

이 문서는 현재 파일의 동작을 설명하며 실제 서버 배포·장애 시험의 완료를 뜻하지 않는다.
