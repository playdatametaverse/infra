# terraform/modules/compute/main.tf

[소스](../../../../../../../srcs/aws/terraform/modules/compute/main.tf) · [AWS 목록](../../../../README.md)

기존 EC2 모듈에 Standard 전용 검증·초기 SSH 포트·선택 IAM profile·고정 용량 태그를 반영한다. 데이터 EBS 삭제 보호를 유지한다.

초기 SSH 설정은 sshd의 포트와 systemd ssh.socket의 IPv4 `0.0.0.0`·IPv6 `[::]` 수신 주소를 함께 지정한다. Ubuntu의 `BindIPv6Only=ipv6-only`에서 포트 숫자만 지정하면 IPv4 SSH가 거절되는 문제를 방지한다. 최초 `sshd -t` 전에 `/run/sshd`를 0755로 생성하고, daemon-reload → 활성 socket 재시작 → SSH 서비스 재시작 순서로 적용한다.

이 user_data 수정은 기존 서버 내부 설정을 자동 복구하지 않는다. 기존 EC2는 별도 복구가 필요하며, 이후 Terraform plan의 user_data 변경 및 중지·시작 영향을 확인한 뒤 적용해야 한다. 배스천의 실제 복구 결과와 나머지 노드 상태는 Terraform 검증 기록을 참고한다.

public_ip=true인 노드는 별도 aws_eip/association으로 고정 공인 IP를 관리하며 associate_public_ip_address는 null로 생략한다. 네트워크 모듈의 map_public_ip_on_launch=false가 최초 자동 할당을 막는다. provider가 EIP 연결 후 해당 필드를 true로 읽어 불필요한 교체를 계획하는 문제를 피한다. 마스터·워커·선택 DB처럼 public_ip=false인 노드는 명시적 false를 유지한다.

입력: `name`, `ami_id`, `nodes`, `instance_profiles`, `ssh_port`, `cpu_credits`, `subnet_ids`, `sg_ids`, `key_name`, `public_key`.

출력: `instances`.

최초 가져온 파일을 이번 요구에 맞춰 수정했다. import-manifest.json은 최초 원본 기준을 보존하며 수정본의 현재 해시를 뜻하지 않는다.

[Terraform 검증 기록](../../../../../../aws/terraform-validation.md)을 따른다. 실제 AWS 적용·Ansible 실행·통신 성공을 증명하는 문서가 아니다.
