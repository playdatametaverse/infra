# README.md

실행 안내의 파일별 라우팅 문서다.

- 대응 소스: `srcs/ansible/README.md`
- [원본 파일](../../../srcs/ansible/README.md) · [전체 파일 지도](../kafka-files.md)

## 역할

Kafka 3노드 Ansible의 시작 문서다. 설치 전제, 인벤토리 작성, 검증·실행 명령과 원본의 한계를 설명한다.

## 입력·기본값

문서의 실행 경로는 `srcs/ansible`이다. 예시 인벤토리로 문법을 검사한 뒤 실제 Linux 접속 정보를 가진 `inventory/hosts.local.yml`을 사용한다.

## 처리와 연결

`kafka.yml`과 `inventory/hosts.example.yml`로 안내하며, 파일 탐색은 `docs/ansinle/kafka-files.md`, 원본 추적은 `import-manifest.json`으로 연결한다.

## 확인할 조건

문서의 명령이 실제로 실행됐다는 뜻은 아니다. PostgreSQL·Windows 포트 전달·TLS/SASL·로그 회전 자동화는 구현 범위에 없다.

이 문서는 파일 내용을 기준으로 작성했다. 실제 설치·운영 성공 여부는 [검증 기록](../kafka-validation.md)의 범위와 구분한다.

