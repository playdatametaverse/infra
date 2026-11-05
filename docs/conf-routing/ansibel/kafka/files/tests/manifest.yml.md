# tests/manifest.yml

로컬 검사용 초기 구성 명세의 파일별 라우팅 문서다.

- 대응 소스: `srcs/ansible/tests/manifest.yml`
- [소스 파일](../../../../../../srcs/ansible/tests/manifest.yml) · [묶음 README](../../README.md) · [파일 지도](../../../../../ansinle/kafka-files.md)

## 역할

로컬 검사용 초기 구성 명세.

## 입력·기본값

schema1, 검사 전용 cluster ID, voter 이름·ID·주소·포트·data_dir·directory ID.

## 처리와 연결

contracts.yml이 읽어 정상 메타데이터와 불일치 사례를 만든다.

## 확인할 조건

실제 Kafka 초기화에 사용하지 않는다. ID는 테스트 픽스처이며 배포용 생성 결과가 아니다.
