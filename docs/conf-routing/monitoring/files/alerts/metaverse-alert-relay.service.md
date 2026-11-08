# metaverse-alert-relay.service

소스: `srcs/monitoring/alerts/metaverse-alert-relay.service`.

Python 중계를 206의 127.0.0.1:9188에 실행한다. DynamicUser, StateDirectory, LoadCredential, ProtectSystem 및 재시작 정책을 사용한다. 웹훅과 로컬 토큰은 root 전용 파일에서 systemd 자격증명으로 전달한다.
