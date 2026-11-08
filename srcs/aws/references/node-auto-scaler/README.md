# 노드 자동 확장 참고 코드

[AWS 작업 폴더](../../README.md) · [원본 저장소](https://github.com/SorryKim/node-auto-scaler/tree/c4d6ba55f5451ac232d74a6acc6aabae27b84049)

**설계 참고용 원본이다. 현재 AWS에서 실행할 코드가 아니다.** 자동 실행 서비스·Ansible·Terraform에 연결하지 않았다. 스크립트는 실제 EC2 생성·종료 명령을 포함한다.

| 파일 | 원본 동작 | 보완할 점 |
| --- | --- | --- |
| scale-out.sh | kubectl top 부하를 보고 Launch Template으로 EC2 생성 | 리전·템플릿 하드코딩, 1회 생성 상한만 있음. 전체 상한·동시 실행 방지·cooldown·오류 처리 필요 |
| scale-out-loop.sh | 현재 디렉터리의 scale-out.sh를 실행하고 10초 대기 | 실행 위치 의존, 반복 호출 간 안전 제어 없음 |
| scale-in.sh | 낮은 부하 노드를 drain하고 EC2 종료 | drain 실패 시 종료 차단 없음. 후보 여러 개 삭제 후 최소 노드 수 보장 없음 |

확장 원본은 EC2 실행 뒤 전체 노드 수로 가입을 기다리며 새 인스턴스의 Node identity·Ready를 검증하지 않는다. kubeadm 가입·WireGuard·CNI 준비는 포함하지 않는다. Slack webhook은 원본 예시 문자열이며 알림을 전송하지 않았다.

축소 원본에는 제외 노드와 AWS 사설 DNS 형식 가정이 있다. `--force`·`--delete-emptydir-data`를 사용하므로 Spark 실행 중 작업·로컬 데이터 보호를 별도로 구현해야 한다. 종료할 인스턴스의 클러스터 소유권 확인, drain 성공 확인, 최소 워커 수 유지, Kubernetes Node 정리도 필요하다.

향후 구현은 EC2 생성 → 서버 준비 → kubeadm 가입 → 네트워크·Ready 검증 → 수집 대상 등록 순서로 연결하고, 축소는 작업 종료·배출 확인을 먼저 수행한다. Terraform 관리 범위와 동적 워커의 소유권도 정한다. 이번 확인은 Bash 문법 검사이며 동작 검증이 아니다.
