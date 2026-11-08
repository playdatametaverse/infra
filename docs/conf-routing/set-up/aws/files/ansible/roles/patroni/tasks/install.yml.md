# ansible/roles/patroni/tasks/install.yml

- 대응 소스: `srcs/set-up/aws/ansible/roles/patroni/tasks/install.yml`
- [소스 파일](../../../../../../../../../srcs/set-up/aws/ansible/roles/patroni/tasks/install.yml)

홈서버와 대조한 공통 PostgreSQL 구축 코드에서 독립 복사한 뒤 AWS 런타임 의존성 파일 충돌을 수정했다. 원본 경로와 SHA256, 변경 사유는 import-manifest.json을 참조한다.

원본의 작업·입력·호출 관계는 [공통 역할 설명](../../../../../../../ansibel/kafka/files/roles/patroni/tasks/install.yml.md)을 따른다. 이 복사본은 자체 roles와 playbooks를 사용한다.

고정 의존성의 stat·copy·pip 입력·설치 후 검증은 `{{ patroni_env_dir }}.requirements.txt`를 사용한다. 기존 `{{ patroni_env_dir }}/requirements.txt`는 py-consul 설치 파일이므로 이전 상태 확인에만 사용하고 수정하지 않는다.

`patroni_runtime_components_ready`는 ready 기록·mamba·Python 버전·전체 고정 패키지·드라이버·pip check를 대조한다. 기록 identity 비교는 그보다 먼저 수행한다. `patroni_runtime_requirements_migratable`은 위 검사가 통과하고 requirements_path 기록과 새 파일이 없으며, 이전 파일이 일반 파일이고 기존 고정 목록 또는 확인된 py-consul 파일 SHA256일 때만 true다.

`patroni_runtime_inspect_only`에서는 이전 가능성만 허용하고 파일을 쓰지 않는다. 일반 실행에서는 새 관리 파일을 생성하고 SHA256을 확인한 다음 requirements_path를 ready 기록에 추가한다. 새 파일이 이미 있으면 덮어쓰지 않으며, 경로 이전 중단 후 정상 파일이 남은 경우 다음 실행에서 기록을 마무리할 수 있다. 이전 완료 후 파일 누락·내용 변경·패키지 불일치는 보호 검사에서 중단한다.

새 설치에서도 패키지 설치 후 관리 파일 해시를 재확인한 뒤 ready 기록을 남긴다. DB 초기화·삭제·서비스 재시작은 이 파일 경로 복구 작업에 포함하지 않는다.

이 파일의 정적 검증과 실제 배포 결과는 별개다. 실행 상태는 작업 폴더의 validation.md를 확인한다.
