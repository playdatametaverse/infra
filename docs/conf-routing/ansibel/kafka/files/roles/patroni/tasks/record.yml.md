# roles/patroni/tasks/record.yml

DB 초기화 완료 기록의 파일별 라우팅 문서다.

- 대응 소스: `srcs/ansible/roles/patroni/tasks/record.yml`
- [소스 파일](../../../../../../../../srcs/ansible/roles/patroni/tasks/record.yml) · [묶음 README](../../../../README.md)

## 역할

Patroni 최초 기동 직후 실제 DB 식별자를 저장해 후속 작업 중단에도 초기화 상태를 보존한다.

## 입력·기본값

pg_controldata 경로와 PostgreSQL 데이터 경로, 클러스터·노드 이름.

## 처리와 연결

LC_ALL=C로 pg_controldata를 실행하고 실제 system identifier를 추출한다. Patroni 설정 디렉터리의 initialized.json에 schema·system_id·cluster·node·data_dir를 소유 사용자/그룹과0600으로 기록한다.

## 확인할 조건

구축 playbook에서 service 직후 호출하며 전체 클러스터 검증 완료까지 미루지 않는다. 조회 전용 verify에서는 호출하지 않는다. 이후 데이터 유실·다른 저장소 교체를 검사하는 근거다.
