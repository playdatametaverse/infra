# roles/kafka/tasks/validate.yml

원격 연결 전 입력 계약 검사의 파일별 라우팅 문서다.

- 대응 소스: `srcs/ansible/roles/kafka/tasks/validate.yml`
- [소스 파일](../../../../../../../../srcs/ansible/roles/kafka/tasks/validate.yml) · [묶음 README](../../../../README.md) · [파일 지도](../../../../../../../ansinle/kafka-files.md)

## 역할

원격 연결 전 입력 계약 검사.

## 입력·기본값

전체 3노드, 명시 node.id·광고 주소, SSH 사용자, 포트, Linux 경로, heap MB, PLAINTEXT·RF3·minISR2.

## 처리와 연결

전체 그룹과 부분 limit 여부, 필수 값·범위·중복을 assert로 확인한다. 포트와 heap은 숫자로만 된 정수 표현이어야 하며, 수신·광고 호스트는 공백 없는 영문·숫자·점·밑줄·하이픈 표현을 받는다.

## 확인할 조건

노드 증설·다른 보안 방식과 문서용 주소를 허용하지 않는다. 설치나 서버 상태 변경은 없다.

이 문서는 현재 파일의 동작을 설명하며 실제 서버 배포·장애 시험의 완료를 뜻하지 않는다.
