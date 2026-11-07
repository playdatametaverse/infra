# references/node-auto-scaler/scale-out.sh

[소스](../../../../../../srcs/aws/references/node-auto-scaler/scale-out.sh) · [AWS 목록](../../../README.md)

CPU·메모리 임계값으로 Launch Template에서 EC2를 생성하고 전체 노드 수 증가를 기다린다. 전체 상한·가입 설정·신규 Ready 검증이 없으므로 참고용이다.

[원본 파일](https://github.com/SorryKim/node-auto-scaler/blob/c4d6ba55f5451ac232d74a6acc6aabae27b84049/scale-out.sh)을 로직 수정 없이 가져오고 CRLF를 LF로 변환했다. 커밋·해시는 import-manifest.json에 기록했다.

검증 범위와 실행 전 제약은 AWS 목록의 검증 기록 및 해당 하위 README를 따른다.
