# roles/etcd/tasks/main.yml

etcd 전체 구성 연결의 파일별 라우팅 문서다.

- 대응 소스: `srcs/ansible/roles/etcd/tasks/main.yml`
- [소스 파일](../../../../../../../../srcs/ansible/roles/etcd/tasks/main.yml) · [묶음 README](../../../../README.md) · [파일 지도](../../../../../../../ansinle/kafka-files.md)

## 역할

etcd 전체 구성 연결.

## 입력·기본값

etcd 전체 3멤버 인벤토리와 대상 Ubuntu 팩트.

## 처리와 연결

validate → prepare → inspect → install → configure → start → record 순서로 연결한다.

## 확인할 조건

초기 구성에는 전체 멤버와 linear 실행이 필요하다. 순차 변경 적용은 상위 play의 serial 1에서 apply를 호출한다.

이 문서는 현재 구현을 설명하며 실제 서버 배포 완료를 뜻하지 않는다.
