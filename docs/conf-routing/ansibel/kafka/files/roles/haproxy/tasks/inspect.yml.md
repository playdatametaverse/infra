# roles/haproxy/tasks/inspect.yml

기존 HAProxy 관리 범위 확인의 파일별 라우팅 문서다.

- 대응 소스: `srcs/ansible/roles/haproxy/tasks/inspect.yml`
- [소스 파일](../../../../../../../../srcs/ansible/roles/haproxy/tasks/inspect.yml) · [묶음 README](../../../../README.md)

## 역할

지원 OS와 전용 설정·서비스의 소유 기록을 읽기 전용으로 확인한다.

## 입력·기본값

Ubuntu 24.04 amd64·systemd 팩트, managed.json·설정 파일·systemd unit 경로.

## 처리와 연결

기존 경로를 stat으로 확인하고, 관리 기록이 있으면 JSON을 읽어 schema·owner·버전·바이너리·설정 파일·서비스 이름을 대조한다.

## 확인할 조건

기록 없는 기존 설정·서비스, 심볼릭 링크, 손상 기록, 다른 관리 범위는 자동으로 채택하거나 덮어쓰지 않는다. 기존 다른 서비스의 HAProxy 설정은 조사·변경 대상이 아니다.
