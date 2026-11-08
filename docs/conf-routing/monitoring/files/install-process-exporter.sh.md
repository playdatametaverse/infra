# install-process-exporter.sh

소스: `srcs/monitoring/install-process-exporter.sh`.

대상 WSL에서 root로 `bash install-process-exporter.sh 199`처럼 실행한다. 199~206만 받으며 같은 폴더의 `process-exporter.yml`과 `process-exporter.override.conf`가 필요하다. 설치되지 않았을 때만 apt 패키지를 설치한다. 기존 exporter 설정·defaults·drop-in을 `/var/backups/metaverse-process-exporter/`에 백업하고 exporter만 재시작한다. 앱·Kafka·DB·WSL은 재시작하지 않는다.

206은 127.0.0.1:9256, 다른 노드는 0.0.0.0:9256에 바인딩한다. 스레드·자식 자동 그룹화를 끄고 smaps/PSS를 수집한다. 199·200은 미러링 모드용 `metaverse-process-firewall.service`를 만들어 INPUT의 TCP 9256만 `MV_PROCESS` 체인으로 보낸다. loopback과 206 IPv4만 허용하고 나머지는 거절하며 IPv6는 loopback만 허용한다. unit은 부팅 시 다시 적용한다. 실제 재부팅 검증은 별도다.

201~205 Windows 포트프록시·방화벽 및 206 Prometheus job 병합은 이 스크립트가 수행하지 않는다. Ubuntu 패키지 버전은 해당 OS 저장소의 버전을 사용한다.
