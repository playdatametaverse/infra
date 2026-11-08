# tests/inventory.yml

로컬 계약 검사용 가상 노드 목록의 파일별 라우팅 문서다.

- 대응 소스: `srcs/ansible/tests/inventory.yml`
- [소스 파일](../../../../../../srcs/ansible/tests/inventory.yml) · [묶음 README](../../README.md) · [파일 지도](../../../../../ansinle/kafka-files.md)

## 역할

로컬 계약 검사용 가상 노드 목록.

## 입력·기본값

ansible_connection=local, alpha·bravo·charlie, ID 11·27·45, 검사 전용 주소와 heap 512 MB, Ubuntu24.04 팩트 입력.

## 처리와 연결

모든 작업을 관리 PC 로컬 연결로 실행하며 노드 이름의 숫자와 무관한 명시 ID를 제공한다. kafka_pair 그룹은 2노드 거부 검사에 사용한다.

## 확인할 조건

주소·heap·OS 팩트는 검사 자료이며 운영 배포 입력값이 아니다.
