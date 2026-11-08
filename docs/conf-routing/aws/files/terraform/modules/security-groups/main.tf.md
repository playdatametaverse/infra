# terraform/modules/security-groups/main.tf

[소스](../../../../../../../srcs/aws/terraform/modules/security-groups/main.tf) · [AWS 목록](../../../../README.md)

역할별 보안그룹을 만들고 ID를 출력한다. 실제 허용 규칙은 security-rules 모듈에 있다. 입력 name은 SG 고유 이름에 사용하며 선택 입력 display_name은 Name 태그 접두사에만 사용한다. display_name 미지정 시 기존 name을 그대로 쓰므로 PostgreSQL 등 다른 호출부의 동작은 유지된다.

[원본 파일](https://github.com/encore-ai-campus/mlo-01-p3-team2/blob/82760620ae9c29a55f69aef3fd75f4fd9f4ba059/aws-infra/infra/terraform/modules/security-groups/main.tf)을 가져온 뒤 표시 이름 분리 입력을 추가했다. import-manifest.json의 커밋·해시는 최초 가져오기 기준이다.

검증 범위와 실행 전 제약은 AWS 목록의 검증 기록 및 해당 하위 README를 따른다.
