# roles/haproxy/tasks/validate.yml

HAProxy 입력 검사의 파일별 라우팅 문서다.

- 대응 소스: `srcs/ansible/roles/haproxy/tasks/validate.yml`
- [소스 파일](../../../../../../../../srcs/ansible/roles/haproxy/tasks/validate.yml) · [묶음 README](../../../../README.md)

## 역할

원격 파일을 변경하기 전에 그룹·버전·해시·주소·포트·시간값·경로를 검사한다.

## 입력·기본값

haproxy·postgresql 대상 그룹, HAProxy 기본값, PostgreSQL과 Patroni의 광고 주소·포트.

## 처리와 연결

고정 3.2 버전과 SHA256, 구분된 읽기·쓰기 포트, 같은 TCP client/server timeout, 안전한 서비스 이름과 Linux 경로를 단언한다. 각 PostgreSQL 호스트의 연결·상태 검사 주소와 포트도 확인한다.

## 확인할 조건

WSL /mnt 경로·부모 디렉터리 이동·설정 삽입 문자를 거부한다. 원격 OS 검사는 inspect가 담당한다. 입력 문법 검사는 실제 통신 가능성을 증명하지 않는다.

## 현재 홈서버 반영 (2026-11-08)

`haproxy_cdc_profile`은 boolean이어야 한다. 활성화 시 bind는 127.0.0.1이어야 하고 HAProxy와 PostgreSQL이 같은 인벤토리 호스트여야 한다.
