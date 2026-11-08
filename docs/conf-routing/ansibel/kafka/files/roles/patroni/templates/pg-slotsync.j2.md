# roles/patroni/templates/pg-slotsync.j2

- 대응 소스: `srcs/ansible/roles/patroni/templates/pg-slotsync.j2`
- [소스 파일](../../../../../../../../srcs/ansible/roles/patroni/templates/pg-slotsync.j2)

## 역할·입력·처리

`/usr/local/bin/pg-slotsync` wrapper를 만든다. `patroni_config_dir`의 slotsync.env를 export하고 `/usr/local/bin/standby-slots-sync`에 모든 인자를 전달한다. 서비스·callback·before_stop이 동일한 환경을 사용한다.
