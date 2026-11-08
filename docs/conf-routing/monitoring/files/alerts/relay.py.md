# relay.py

소스: `srcs/monitoring/alerts/relay.py`.

credential은 systemd 자격증명을 읽고 discord_send는 Discord의 메시지 생성 응답을 확인한다. Relay.handle은 배치를 검증하고 Relay.deliver는 라벨+startsAt으로 장애를 구분하여 SQLite에 성공 전송 상태를 저장한다. availability는 최초 및 복구만, resource는 600초 간격이다. MissingSeries/Paused는 복구로 보내지 않는다. Handler는 loopback HTTP에서 Bearer 인증·크기 제한을 적용하고 실패 시 503을 반환한다. 시작부는 고정 포트와 상태 DB를 연결한다. 외부 의존 패키지는 없다. 지정 분석기 누락으로 AST·단위 검사·수동 대조를 사용했다.

`process_query`는 허용된 home-199~206만 대상으로 CPU 정규화·PSS 비율·프로세스 개수·up을 하나의 PromQL로 만든다. `process_context`는 loopback Prometheus를 3초 제한으로 조회한다. `format_process_context`는 정상 수집 중 실행 그룹 최대 8개를 표시하고 결측을 0으로 바꾸지 않는다. `Relay`의 선택적 `context` 호출은 중복 억제 뒤 자원 경고에만 적용하며 실패해도 기본 경고는 전송한다. main에서 실제 조회 함수를 연결한다. 204·205 배포 전 안내는 앱 배포 시 갱신 대상이다.
