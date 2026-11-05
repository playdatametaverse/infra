# inventory/hosts.example.yml

별도 환경용 3노드 인벤토리 예시의 파일별 라우팅 문서다.

- 대응 소스: `srcs/ansible/inventory/hosts.example.yml`
- [소스 파일](../../../../../../srcs/ansible/inventory/hosts.example.yml) · [묶음 README](../../README.md) · [파일 지도](../../../../../ansinle/kafka-files.md)

## 역할

별도 환경용 3노드 인벤토리 예시.

## 입력·기본값

문서용 192.0.2.x 주소, 명시 node.id 1·2·3, SSH 27, 광고 9097·9098, 사용자 CHANGE_ME와 heap null.

## 처리와 연결

호스트 이름에 의존하지 않고 명시 주소·ID·포트를 공통 역할에 제공한다.

## 확인할 조건

문서용 주소와 미입력 사용자·heap은 실행 검사에서 거부된다. 실제 홈서버 주소는 home-server/inventory에 있다.

이 문서는 현재 파일의 동작을 설명하며 실제 서버 배포·장애 시험의 완료를 뜻하지 않는다.
