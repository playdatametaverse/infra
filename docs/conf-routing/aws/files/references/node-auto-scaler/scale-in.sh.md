# references/node-auto-scaler/scale-in.sh

[소스](../../../../../../srcs/aws/references/node-auto-scaler/scale-in.sh) · [AWS 목록](../../../README.md)

저부하 노드를 고른 뒤 사용자 응답을 받아 drain·EC2 종료를 수행한다. drain 실패 차단과 삭제 후 최소 수 보장이 없어 참고용이다.

[원본 파일](https://github.com/SorryKim/node-auto-scaler/blob/c4d6ba55f5451ac232d74a6acc6aabae27b84049/scale-in.sh)을 로직 수정 없이 가져오고 CRLF를 LF로 변환했다. 커밋·해시는 import-manifest.json에 기록했다.

검증 범위와 실행 전 제약은 AWS 목록의 검증 기록 및 해당 하위 README를 따른다.
