# roles/etcd/templates/etcd.yml.j2

etcd 서버 설정 템플릿의 파일별 라우팅 문서다.

- 대응 소스: `srcs/ansible/roles/etcd/templates/etcd.yml.j2`
- [소스 파일](../../../../../../../../srcs/ansible/roles/etcd/templates/etcd.yml.j2) · [묶음 README](../../../../README.md) · [파일 지도](../../../../../../../ansinle/kafka-files.md)

## 역할

etcd 서버 설정 템플릿.

## 입력·기본값

수신·광고 주소와 포트, 멤버 목록, 토큰, 데이터 경로.

## 처리와 연결

HTTP client/peer URL과 gRPC gateway를 설정한다. initial-cluster-state new는 최초 고정 멤버 bootstrap 값이다.

## 확인할 조건

기존 데이터가 있으면 etcd가 bootstrap 옵션 대신 저장된 membership을 사용한다. 재실행 전에 inspect로 같은 기록과 저장소를 확인한다.

이 문서는 현재 구현을 설명하며 실제 서버 배포 완료를 뜻하지 않는다.
