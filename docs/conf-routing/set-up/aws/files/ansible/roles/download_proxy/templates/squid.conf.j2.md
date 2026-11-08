# ansible/roles/download_proxy/templates/squid.conf.j2

- 대응 소스: `srcs/set-up/aws/ansible/roles/download_proxy/templates/squid.conf.j2`
- [소스 파일](../../../../../../../../../srcs/set-up/aws/ansible/roles/download_proxy/templates/squid.conf.j2)

배스천 사설 주소:3128에만 수신한다. DB 3대 /32·HTTP 80/HTTPS 443만 허용하고 내부망 및 IMDS 목적지는 차단한다.

이 파일의 정적 검증과 실제 배포 결과는 별개다. 실행 상태는 작업 폴더의 validation.md를 확인한다.
