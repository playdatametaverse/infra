# roles/patroni/templates/patroni.service.j2

Patroni systemd 템플릿의 파일별 라우팅 문서다.

- 대응 소스: `srcs/ansible/roles/patroni/templates/patroni.service.j2`
- [소스 파일](../../../../../../../../srcs/ansible/roles/patroni/templates/patroni.service.j2) · [묶음 README](../../../../README.md)

## 역할

Patroni가 PostgreSQL 프로세스를 관리하도록 전용 Python 런타임으로 시작한다.

## 입력·기본값

PostgreSQL 사용자·그룹, patroni_env_dir, patroni_config_file.

## 처리와 연결

network-online 후 Patroni 실행, HUP reload, RuntimeDirectory=postgresql, KillMode=process, 실패 시 재시작을 지정한다.

## 확인할 조건

HAProxy·etcd 기동을 같은 unit에 묶지 않는다. PostgreSQL의 운영 재시작 필요 설정은 별도 apply 단계에서 처리한다.
