# ansible/playbooks/postgresql-preflight.yml

- 대응 소스: `srcs/set-up/aws/ansible/playbooks/postgresql-preflight.yml`
- [소스 파일](../../../../../../../srcs/set-up/aws/ansible/playbooks/postgresql-preflight.yml)

홈서버와 대조한 공통 PostgreSQL 구축 코드의 독립 복사본이다. 원본 경로와 SHA256은 import-manifest.json을 참조한다. 이 복사본은 각 play에 db_download_environment를 추가하여 사설 노드의 다운로드가 프록시를 이용하게 한다.

원본의 작업·입력·호출 관계는 [공통 역할 설명](../../../../../ansibel/kafka/files/playbooks/postgresql-preflight.yml.md)을 따른다. 이 복사본은 자체 roles와 playbooks를 사용한다.

이 파일의 정적 검증과 실제 배포 결과는 별개다. 실행 상태는 작업 폴더의 validation.md를 확인한다.
