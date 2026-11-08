# roles/etcd/tasks/record.yml

etcd 최초 구성 완료 기록 보존의 파일별 라우팅 문서다.

- 대응 소스: `srcs/ansible/roles/etcd/tasks/record.yml`
- [소스 파일](../../../../../../../../srcs/ansible/roles/etcd/tasks/record.yml) · [묶음 README](../../../../README.md) · [파일 지도](../../../../../../../ansinle/kafka-files.md)

## 역할

etcd 최초 구성 완료 기록 보존.

## 입력·기본값

실행 중인 전체 멤버와 실제 member/snap/db.

## 처리와 연결

health 성공 뒤 일반 저장소 파일을 확인하고 schema·이름·cluster ID·member ID를 initialized.json에 저장한다.

## 확인할 조건

기록 저장은 구축 경로에서만 수행한다. 기존 식별자가 달라지면 health에서 거부하므로 새 값으로 덮어쓰지 않는다.

이 문서는 현재 구현을 설명하며 실제 서버 배포 완료를 뜻하지 않는다.
