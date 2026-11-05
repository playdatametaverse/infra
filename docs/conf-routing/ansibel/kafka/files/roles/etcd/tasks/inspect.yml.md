# roles/etcd/tasks/inspect.yml

etcd 기존 데이터와 관리 기록 조사의 파일별 라우팅 문서다.

- 대응 소스: `srcs/ansible/roles/etcd/tasks/inspect.yml`
- [소스 파일](../../../../../../../../srcs/ansible/roles/etcd/tasks/inspect.yml) · [묶음 README](../../../../README.md) · [파일 지도](../../../../../../../ansinle/kafka-files.md)

## 역할

etcd 기존 데이터와 관리 기록 조사.

## 입력·기본값

etcd_data_dir, cluster.json, initialized.json, 서비스 상태.

## 처리와 연결

데이터·member·snap·wal 디렉터리의 심볼릭 링크를 거부하고 관리 기록과 현재 토큰·버전·멤버 목록을 대조한다. 기존 실행 상태를 저장한다.

## 확인할 조건

관리 기록 없는 데이터, 손상된 기록, 초기화 완료 이후 db 또는 WAL 유실은 자동 재구축하지 않는다. 읽기 오류를 빈 데이터로 취급하지 않는다.

이 문서는 현재 구현을 설명하며 실제 서버 배포 완료를 뜻하지 않는다.
