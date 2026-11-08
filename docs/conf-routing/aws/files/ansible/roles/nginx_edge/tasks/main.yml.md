# ansible/roles/nginx_edge/tasks/main.yml

[소스](../../../../../../../../srcs/aws/ansible/roles/nginx_edge/tasks/main.yml) · [AWS 목록](../../../../../README.md)

도메인·IP·TLS 파일·앱 경로와 홈 피어 등록을 검사한다. 기본 사이트 자동 시작을 막고 Nginx를 설치한다. 정적 점검 문서와 전체 후보 설정을 만들고 nginx -t 통과 후 백업을 남겨 nginx.conf로 반영한다. 서비스 자동 시작과 healthz 200·비허용 요청 403을 확인한다.

[검증 범위](../../../../../../../aws/edge-validation.md)는 로컬 검사이며 실제 AWS 적용·재부팅·홈서버 통신 완료를 의미하지 않는다.
