# terraform/modules/autoscaler-worker/main.tf

[소스](../../../../../../../srcs/aws/terraform/modules/autoscaler-worker/main.tf) · [AWS 목록](../../../../README.md)

한 워커 계정의 전용 공개키·Launch Template·생성/종료 IAM 역할을 만든다. platform에서 계정 3·4·5별로 호출하며 EC2 자체는 만들지 않는다.

입력은 project, account_key, account_id, region, controller_role_arn, ami_id, subnet_id, security_group_id, public_key, ssh_port, root_gib다. AMI에서 루트 장치 이름을 읽고 t3.medium·Standard·사설 NIC·IMDSv2·암호화 gp3·종료 시 루트 삭제를 설정한다. cloud-init은 노드 식별 정보와 IPv4/IPv6 SSH만 준비한다. instance/volume/network-interface에는 추가 워커 소유 태그를 설정한다. Terraform이 관리하는 템플릿 자체는 ManagedBy=terraform을 유지한다.

IAM 신뢰 대상은 마스터 역할 한 개다. 생성은 지정 템플릿·AMI·키·서브넷·SG와 medium/동적 태그로 제한한다. 종료는 Project·Account·Role·Capacity·ManagedBy가 모두 맞는 인스턴스만 허용한다. 태그 권한은 생성 시에만 주며 기존 고정 노드 재태깅, PassRole, 템플릿 변경을 허용하지 않는다. 조회는 서울 리전으로 제한한다.

출력 config는 계정·역할·템플릿 ID/숫자 버전·사양·추가 한도 1·태그·키·네트워크다. policy_json은 모의 테스트에서 권한 조건을 확인하기 위한 공개 정책 문서다. 한도·승인·drain 판단을 이 모듈이 강제하는 것은 아니며 후속 스케일러가 필요하다. 실제 AWS RunInstances/TerminateInstances 권한 검증은 미실시다.
