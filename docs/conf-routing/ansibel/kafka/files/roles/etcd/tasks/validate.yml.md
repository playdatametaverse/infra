# roles/etcd/tasks/validate.yml

원격 접속 전 etcd 입력 검사의 파일별 라우팅 문서다.

- 대응 소스: `srcs/ansible/roles/etcd/tasks/validate.yml`
- [소스 파일](../../../../../../../../srcs/ansible/roles/etcd/tasks/validate.yml) · [묶음 README](../../../../README.md) · [파일 지도](../../../../../../../ansinle/kafka-files.md)

## 역할

원격 접속 전 etcd 입력 검사.

## 입력·기본값

멤버 그룹, SSH 사용자, 명시 토큰, 포트·주소·경로, 버전·체크섬.

## 처리와 연결

전체 3멤버 대상 여부와 이름·주소·포트·경로·시간값을 검사한다.

## 확인할 조건

일부 노드만 지정한 실행, /mnt 데이터 경로, 문서용 주소, 지원하지 않는 인증·버전을 거부한다.

이 문서는 현재 구현을 설명하며 실제 서버 배포 완료를 뜻하지 않는다.
