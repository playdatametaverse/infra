# ansible/roles/common/templates/sshd-hardening.conf.j2

[소스](../../../../../../../../srcs/aws/ansible/roles/common/templates/sshd-hardening.conf.j2) · [AWS 목록](../../../../../README.md)

비밀번호·root 로그인을 끄고 공개키 인증을 켜는 sshd drop-in이다. 배스천에는 TCP 포워딩을 허용한다. SSH 포트를 변경하지 않는다.

[원본 파일](https://github.com/encore-ai-campus/mlo-01-p3-team2/blob/82760620ae9c29a55f69aef3fd75f4fd9f4ba059/platform/roles/common/templates/sshd-hardening.conf.j2)을 내용 수정 없이 가져왔다. 커밋·해시는 import-manifest.json에 기록했다.

검증 범위와 실행 전 제약은 AWS 목록의 검증 기록 및 해당 하위 README를 따른다.
