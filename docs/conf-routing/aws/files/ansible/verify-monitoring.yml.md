# ansible/verify-monitoring.yml

[소스](../../../../../srcs/aws/ansible/verify-monitoring.yml) · [AWS 목록](../../README.md)

서비스 자동 시작·실행 상태, 배스천에서 대상별 9105 지표 응답을 검사한다. hostvars로 대상 주소를 보존한다. CPU·메모리·루트 파일시스템·디스크 IO 샘플과 네 collector 성공을 요구한다. .206·HTTPS·Pod·재부팅은 검사하지 않는다.

실제 AWS 적용과 .206 수집은 미검증이다. 실행 조건은 AWS Ansible README, 검증 범위는 exporter 검증 기록을 따른다.
