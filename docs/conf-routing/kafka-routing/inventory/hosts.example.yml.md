# inventory/hosts.example.yml

3노드 인벤토리 예시의 파일별 라우팅 문서다.

- 대응 소스: `srcs/ansible/inventory/hosts.example.yml`
- [원본 파일](../../../../srcs/ansible/inventory/hosts.example.yml) · [전체 파일 지도](../../kafka-files.md)

## 역할

Kafka를 설치할 서버 그룹과 접속 변수의 작성 형식을 제공한다.

## 입력·기본값

`ansible_user: playdata`, `ansible_host: "{{ ip }}"`. `kafka-1`, `kafka-2`, `kafka-3`에 문서용 주소 `192.0.2.11`~`.13`을 넣었다.

## 처리와 연결

실제 적용 시 별도의 `hosts.local.yml`에 Linux SSH 사용자·키·포트와 실제 `ip`를 지정한다. `ip`는 Kafka 수신·광고·controller voter 주소에도 쓰인다.

## 확인할 조건

예시 파일 그대로 배포하면 사전검사가 거부한다. WSL의 Windows SSH 접속과 Linux SSH 접속을 혼동하지 않는다. 비밀번호를 이 파일에 기록하지 않는다.

이 문서는 파일 내용을 기준으로 작성했다. 실제 설치·운영 성공 여부는 [검증 기록](../../kafka-validation.md)의 범위와 구분한다.

