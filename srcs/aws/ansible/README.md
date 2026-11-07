# AWS Ansible 재사용 역할

[AWS 작업 폴더](../README.md)

역할과 원본 `requirements.txt`만 가져왔다. 실행 playbook·실제 inventory·계정 키는 없다. 기존 홈서버 Ansible이나 AWS PostgreSQL 실행 파일에서 이 역할을 호출하도록 변경하지 않았다.

| 역할 | 현재 동작 | 적용 전 확인 |
| --- | --- | --- |
| common | 패키지·사용자·sudo·SSH 보안 설정·UTC·chrony와 검증 | authorized_keys의 exclusive 적용으로 기존 키를 교체함. sudo 권한과 사용자 입력 재검토 필요 |
| pkg | 미설치 패키지 설치, apt 저장소 등록 보조 tasks | 이미 설치된 패키지의 버전 업그레이드를 보장하지 않음. tasks_from 지정 필요 |
| firewall | nftables input 규칙·부팅 서비스, 연결 확인과 시간 제한 rollback | 원본 역할별 주소 정책이며 Kubernetes·WireGuard·지표 포트 정책 없음 |

common은 Amazon Time Sync 주소 `169.254.169.123` 사용을 검사하므로 그대로 홈서버 WSL에 적용하지 않는다. 배스천 SSH 포워딩 설정은 있으나 Prometheus 터널·재접속 서비스는 없다.

firewall은 SSH `22`를 고정 사용한다. 현재 문서의 AWS SSH `27` 계획과 맞지 않으며, Kubernetes CNI·WireGuard의 forwarding과 UDP 정책도 추가해야 한다. 기존 역할 간 허용은 특정 출발지의 SSH 외 포트를 넓게 허용하므로 새 역할별 최소 포트 정책으로 다시 설계한다. rollback 기능만으로 목표 서버 접속 보존이 검증된 것은 아니다.

`requirements.txt`의 `ansible==14.4.0`은 이전 프로젝트의 선언을 그대로 보존했다. 현재 실행 환경에서 설치하거나 Ansible 구문·실행 검증을 한 것은 아니다. 필요한 collection과 Python·Ansible 호환성은 진입점 작성 시 확인한다.

Nginx·HTTPS, WireGuard, containerd·kubeadm·CNI, Spark Operator, exporter·Prometheus 터널은 아직 포함하지 않는다.
