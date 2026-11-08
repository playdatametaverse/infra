# process-exporter.override.conf

소스: `srcs/monitoring/process-exporter.override.conf`.

`/etc/systemd/system/prometheus-process-exporter.service.d/override.conf`에 설치한다. prometheus 계정에 CAP_SYS_PTRACE·CAP_DAC_READ_SEARCH를 서비스 한정으로 부여하여 다른 계정의 smaps를 읽는다. 사용자가 2026-11-08 승인한 권한이다. NoNewPrivileges, ProtectSystem=strict, ProtectHome, PrivateTmp로 쓰기·새 권한 획득을 제한한다. 커널에 없는 /proc/PID/io는 이 권한으로 생성되지 않는다.
