# roles/kafka/tasks/main.yml

Kafka 설치와 클러스터 구성의 파일별 라우팅 문서다.

- 대응 소스: `srcs/ansible/roles/kafka/tasks/main.yml`
- [원본 파일](../../../../../../srcs/ansible/roles/kafka/tasks/main.yml) · [전체 파일 지도](../../../../kafka-files.md)

## 역할

노드별 계산부터 설치·설정·클러스터 ID·스토리지 준비·기동·검증 연결까지 담당한다.

## 입력·기본값

호스트 이름 끝 숫자에서 `kafka_node_id`를 만든다. RAM과 heap 비율·최소·최댓값으로 `kafka_heap_mb`를 계산한다. 전체 `groups['kafka']`, 각 호스트의 `ip`, Java 경로와 Kafka 기본 변수를 사용한다.

## 처리와 연결

서비스 사용자와 디렉터리 → 설치 파일 존재 검사 → 필요 시 미러 다운로드·SHA512 확인·압축 해제 → 링크·템플릿 배포 → 각 노드 meta.properties에서 cluster.id 조회 → 서로 다른 ID가 있으면 중단 → ID가 없으면 한 번 생성 → 기존 ID 조회가 빈 노드 포맷 → systemd 시작 → 실행 중이던 서비스의 설정 변경 시 재시작 → broker 포트 대기 → `verify.yml` 순서다.

## 확인할 조건

클러스터 ID 조회 명령은 오류를 빈 결과로 처리할 수 있다. 기존 데이터 경로·권한 확인이 필요하다. 설치 파일이 이미 있으면 tarball 재검증을 생략한다. 이 작업에는 순차 재시작·전체 장애 복구 자동화가 없다.

이 문서는 파일 내용을 기준으로 작성했다. 실제 설치·운영 성공 여부는 [검증 기록](../../../../kafka-validation.md)의 범위와 구분한다.

