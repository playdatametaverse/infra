# tests/contracts.yml

Kafka 입력·템플릿·초기 기록 계약 검사의 파일별 라우팅 문서다.

- 대응 소스: `srcs/ansible/tests/contracts.yml`
- [소스 파일](../../../../../../srcs/ansible/tests/contracts.yml) · [묶음 README](../../README.md) · [파일 지도](../../../../../ansinle/kafka-files.md)

## 역할

Kafka 입력·템플릿·초기 기록 계약 검사.

## 입력·기본값

tests/inventory.yml, tests/manifest.yml, contract_case와 선택적 contract_group.

## 처리와 연결

실제 prepare·validate-state 역할을 호출하고 설정을 메모리에서 렌더링한다. 정상·최초·누락·중복·주소/경로/메타데이터 불일치와 initialized-record의 완료 기록 불일치 사례를 검사한다.

## 확인할 조건

SSH·패키지 설치·서비스 기동은 없다. 실패 사례는 종료 코드가 0이 아니며 해당 assert에서 실패했는지 확인해야 한다.
