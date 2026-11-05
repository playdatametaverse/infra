# roles/patroni/files/requirements.txt

Patroni 런타임 의존성 파일의 1:1 문서다.

- 대응 소스: `srcs/ansible/roles/patroni/files/requirements.txt`
- [소스 파일](../../../../../../../../srcs/ansible/roles/patroni/files/requirements.txt) · [묶음 README](../../../../README.md) · [파일 지도](../../../../../../../ansinle/kafka-files.md)

## 역할과 출처

`docs/ansinle/requirements.txt`를 바이트 변경 없이 복사한 파일이다. Ansible 관리 PC의 `srcs/ansible/requirements.txt`와 용도가 다르며, 각 PostgreSQL 노드의 전용 Python 3.13.18 환경에 설치한다.

Patroni 4.1.5의 etcd3·psycopg2-binary extras와 원자료의 고정 의존성 버전을 포함한다. `roles/patroni/tasks/install.yml`에서 이 파일을 원격 실행 환경으로 복사하고 설치한다.

## 변경 영향과 검증

설치 작업은 파일 SHA256을 런타임 관리 기록에 보관하고 모든 명시 버전, 드라이버 import, `pip check` 결과를 검증한다. 파일을 변경해도 운영 환경을 자동 갱신하지 않는다. 기존 완료 기록과 달라지면 유지보수 절차가 필요하다는 오류로 중단한다.

로컬 WSL의 임시 환경에서 이 파일 전체 설치, Python 3.13.18, Patroni 4.1.5, etcd3·psycopg2 import와 pip check를 확인했다. 실제 대상 3노드 설치 결과를 의미하지 않는다.
