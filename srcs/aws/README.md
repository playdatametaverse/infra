# AWS 인프라 작업 폴더

이 폴더는 AWS 소스의 진입점이다. **구성을 이해하려면 [AWS 구성](../../docs/aws/README.md), 입력과 실행 방법을 보려면 [Terraform 실행 안내](terraform/README.md)**를 읽는다. Terraform 코드·mock 검증과 계정 인증·기존 state 버킷 연결을 완료했다. EC2·NAT 등 인프라 배포와 후속 Ansible 작업은 아직이다.

| 위치 | 내용 | 상태 |
| --- | --- | --- |
| [terraform](terraform/README.md) | 기본 인프라·state·OIDC 역할·선택 DB의 독립 실행 구성 | 정적·mock 검증, 계정 인증·backend init 완료. 나머지 입력 및 plan 필요 |
| [ansible](ansible/README.md) | 이전에 가져온 common·pkg·firewall 역할 | 이번 작업에서 변경하지 않음 |
| [references/node-auto-scaler](references/node-auto-scaler/README.md) | 이전 확장·축소 참고 코드 | 실행 연결 안 함, 후속 작업 |
| [import-manifest.json](import-manifest.json) | 최초 가져온 31개 파일의 출처·해시 | 역사적 가져오기 기준 |

파일별 설명은 [AWS 라우팅](../../docs/conf-routing/aws/README.md), 검사 근거는 [Terraform 검증](../../docs/aws/terraform-validation.md), 최초 출처·해시는 [가져오기 검증](../../docs/aws/import-validation.md)에서 확인한다. 이 자료들을 배포할 때마다 순서대로 읽을 필요는 없다. 이전 state·인증 키·AWS 자원은 자동으로 가져오지 않는다.
