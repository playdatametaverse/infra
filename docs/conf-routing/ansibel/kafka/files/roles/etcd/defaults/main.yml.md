# roles/etcd/defaults/main.yml

etcd 공통 기본값의 파일별 라우팅 문서다.

- 대응 소스: `srcs/ansible/roles/etcd/defaults/main.yml`
- [소스 파일](../../../../../../../../srcs/ansible/roles/etcd/defaults/main.yml) · [묶음 README](../../../../README.md) · [파일 지도](../../../../../../../ansinle/kafka-files.md)

## 역할

etcd 공통 기본값.

## 입력·기본값

3.7.3 Linux amd64 URL·SHA256, 디렉터리·서비스 이름, 수신·광고 포트, 검증 대기값.

배포 파일 SHA256은 [공식 GitHub v3.7.3 메타데이터](https://api.github.com/repos/etcd-io/etcd/releases/tags/v3.7.3)의 asset digest와 대조했다. 내려받은 로컬 검증 파일도 같은 해시임을 확인했다. [공식 릴리스](https://github.com/etcd-io/etcd/releases/tag/v3.7.3).

## 처리와 연결

etcd_cluster_token은 환경에서 지정한다. IP는 인벤토리에서 받고 인증 없음·HTTP를 사용한다.

## 확인할 조건

버전·토큰·이름·주소·데이터 경로 변경은 일반 재실행에서 기존 기록과 비교해 거부한다.

이 문서는 현재 구현을 설명하며 실제 서버 배포 완료를 뜻하지 않는다.
