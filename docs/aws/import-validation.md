# AWS 코드 가져오기 검증

확인일: 2026-11-07. 시작 브랜치 `infra;#3`, HEAD `3f9214846f6102ad9d556c700a50a77346ada98a`. 시작 시 추적 파일 변경·스테이징·untracked 파일이 없었다.

원본은 이전 프로젝트 infra 커밋 `82760620ae9c29a55f69aef3fd75f4fd9f4ba059`와 node-auto-scaler 커밋 `c4d6ba55f5451ac232d74a6acc6aabae27b84049`다. [manifest](../../srcs/aws/import-manifest.json)는 원본 31개 파일의 경로·Git blob·목적지 SHA256을 기록한다. Bash 3개 파일은 CRLF 상태의 직접 bash -n 검사에서 실패하여 LF로 변환했다. 변환 전 값은 source_checkout_sha256에 기록했고 나머지 28개는 원본 체크아웃 바이트를 보존했다. Git의 줄바꿈 변환에 따라 다른 환경의 SHA256은 다를 수 있다. 원본 Git 객체 식별자는 git_blob으로 별도 보존했다.

## 검사 범위

| 항목 | 결과 | 범위 |
| --- | --- | --- |
| 원본 대조 | 31개 통과 | 목적지 SHA256 및 LF 정규화 후 원본 Git blob 대조 |
| YAML | 15개 통과 | 파싱과 중복 키 검사 |
| Jinja | 3개 통과 | 템플릿 구문 파싱, 실제 변수 렌더링 아님 |
| Bash | 3개 통과 | LF 확인 및 bash -n, 스크립트 실행 없음 |
| AWS 파일별 문서 | 38:38 통과 | 소스·안내·관리 파일과 대응 문서의 누락·잉여 없음 |
| 로컬 Markdown 연결 | 1,219개 통과 | README·docs·srcs 문서의 링크 파일 존재 확인, 앵커·외부 URL 제외 |

정적 검사는 WSL Ubuntu의 Python yaml·jinja2와 Bash를 사용했다. Terraform CLI는 해당 환경에 없어 Terraform 검증 결과를 주장하지 않는다. Git 변경·스테이징 검토는 이번 AWS 파일 및 관련 문서에 한정한다. 스테이징된 원본 31개의 Git blob도 upstream과 일치했다. `git diff --cached --check`는 원본 scale-in.sh의 마지막 빈 줄 1개를 보고한다. 원본 대조를 유지하기 위해 이 비기능적 공백은 보존하며, EOF 빈 줄 검사를 제외한 공백 검사를 별도로 수행한다.

## 배포 전 남은 검증

- Terraform CLI/provider를 초기화하거나 validate·plan·apply를 실행하지 않았다. 실행 root·backend·계정별 입력은 후속 작성 대상이다.
- Ansible 설치·syntax-check·실제 서버 적용을 하지 않았다. YAML/Jinja 파싱은 collection·변수·권한·원격 명령의 성공을 검증하지 않는다.
- SSH 22 원본과 SSH 27 계획, TCP 전용 보안그룹, Kubernetes·WireGuard·지표 규칙은 배포 전 수정 대상이다.
- 스케일러는 참고 코드이며 EC2 생성·종료·Slack 전송 명령을 실행하지 않았다. 가입·Ready·안전한 축소는 구현되어 있지 않다.
- Python·PowerShell 소스는 추가·변경하지 않았다. 해당 언어별 라우팅 분석 대상 변경은 없다.
- AWS 자원·홈서버 설정·Git 커밋은 이번 가져오기 검증에서 변경하지 않는다.

[작업 폴더](../../srcs/aws/README.md) · [파일별 라우팅](../conf-routing/aws/README.md)
