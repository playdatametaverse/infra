# roles/kafka/tasks/install.yml

Kafka 사용자·경로·배포 파일 설치의 파일별 라우팅 문서다.

- 대응 소스: `srcs/ansible/roles/kafka/tasks/install.yml`
- [소스 파일](../../../../../../../../srcs/ansible/roles/kafka/tasks/install.yml) · [묶음 README](../../../../README.md) · [파일 지도](../../../../../../../ansinle/kafka-files.md)

## 역할

Kafka 사용자·경로·배포 파일 설치.

## 입력·기본값

Kafka 버전·미러 3개·SHA512, 사용자와 설치·데이터·로그·설정 경로.

## 처리와 연결

경로 준비 → 설치 파일 유무 → 필요 시 미러 다운로드·SHA512 확인·압축 해제 → 버전 확인 → 링크 생성.

## 확인할 조건

기존 설치가 있으면 다운로드 해시를 다시 계산하지 않고 설치된 CLI 버전을 확인한다.

이 문서는 현재 파일의 동작을 설명하며 실제 서버 배포·장애 시험의 완료를 뜻하지 않는다.
