# roles/etcd/tasks/verify.yml

etcd 독립 상태 검증의 마지막 단계의 파일별 라우팅 문서다.

- 대응 소스: `srcs/ansible/roles/etcd/tasks/verify.yml`
- [소스 파일](../../../../../../../../srcs/ansible/roles/etcd/tasks/verify.yml) · [묶음 README](../../../../README.md) · [파일 지도](../../../../../../../ansinle/kafka-files.md)

## 역할

etcd 독립 상태 검증의 마지막 단계.

## 입력·기본값

validate·prepare·inspect가 끝난 상태.

## 처리와 연결

초기화 완료 기록이 있는지 확인하고 health로 실제 상태와 보존 식별자를 검사한다.

## 확인할 조건

완료 기록을 자동 생성하지 않으며 설치·서비스 시작·재시작을 수행하지 않는다.

이 문서는 현재 구현을 설명하며 실제 서버 배포 완료를 뜻하지 않는다.
