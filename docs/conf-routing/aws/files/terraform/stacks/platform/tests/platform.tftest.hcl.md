# terraform/stacks/platform/tests/platform.tftest.hcl

[소스](../../../../../../../../srcs/aws/terraform/stacks/platform/tests/platform.tftest.hcl) · [AWS 목록](../../../../../README.md)

AWS provider mock 기반 run 8개로 기본 6대·단일 AZ·NAT 4개·Standard·S3·확장 계약과 입력 거부를 검사한다. 워커 서브넷만 허용하는 TCP 중계 9규칙, 워커 송신의 UDP 제거/TCP 추가, 출력 주소 및 워커 WireGuard 불필요 여부와 중복 포트 거부를 추가했다. 실제 AWS 자원이나 홈서버를 만들지 않는다.

[검증 범위](../../../../../../../aws/kafka-proxy-validation.md)는 로컬 검사이며 실제 AWS·홈서버 적용 및 Kafka 소비 완료를 의미하지 않는다.

확장 기본 비활성, 활성 시 템플릿 3개와 고정 EC2 6대 유지, 숫자 템플릿 버전·계정별 한도, 마스터→배스천 /32 SSH, 전용 역할·키, 공개키 없이 활성화 거부를 추가 검사한다. 별도 autoscaler-worker.tftest.hcl의 1개를 합쳐 platform 루트에서 9개 run을 실행한다.
