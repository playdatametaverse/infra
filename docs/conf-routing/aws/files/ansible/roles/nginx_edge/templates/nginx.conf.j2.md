# ansible/roles/nginx_edge/templates/nginx.conf.j2

[소스](../../../../../../../../srcs/aws/ansible/roles/nginx_edge/templates/nginx.conf.j2) · [AWS 목록](../../../../../README.md)

전용 Nginx 전체 설정이다. 지정 IPv4만 정적 점검 페이지에 접근하고 healthz는 loopback만 허용한다. TLS를 켜면 443과 준비된 인증서를 사용한다. 프록시는 HTTPS에서만 켜며 헤더와 WebSocket 전달을 설정한다. HTTP는 점검 페이지를 유지하고 OIDC 예외·기본 사이트 include는 넣지 않는다.

[검증 범위](../../../../../../../aws/edge-validation.md)는 로컬 검사이며 실제 AWS 적용·재부팅·홈서버 통신 완료를 의미하지 않는다.
