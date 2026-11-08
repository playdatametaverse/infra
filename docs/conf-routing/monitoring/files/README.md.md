# README.md

소스: `srcs/monitoring/README.md`.

대상 6대의 포트 갱신과 201~203의 Kafka·PostgreSQL CPU/PSS 분리 수집을 설명한다. 1분 포트 갱신과 Prometheus 10초 수집을 구분한다. exporter 파일 배치·승인된 읽기 권한·206 전용 방화벽·기존 job 보존·Grafana 3단계 탐색·검증 수치·WSL I/O 수집 한계를 기록한다. AWS 수집은 별도다.

일반 홈서버 5대의 host-detail 대시보드와 전체 현황의 연결 및 Import 순서를 안내한다.

`ip-helper/README.md`의 Windows IP Helper 진단 코드와 201·202 실제 감시 연결 확인, 203 수동 시험 상태를 안내한다.

206 시간 동기화의 실제 변경(Windows W32Time 상시 실행·300초 특별 폴링, WSL timesyncd 비활성화·Hyper-V 동기화 유지), 125초 시간 점프 측정, 서비스 PID 유지, 남은 NTP 오차와 백업 경로를 기록한다. 다른 노드 시간 설정 변경이나 장시간/재부팅 검증 완료를 뜻하지 않는다.

Discord 알림 실행 안내와 AWS 일시정지·웹훅 입력 단계를 연결한다.

199~206 프로세스 수집 경로와 실제 관측 그룹, installer·방화벽·10초 수집, 알림 문맥 및 미배포 앱 제한을 안내한다.
