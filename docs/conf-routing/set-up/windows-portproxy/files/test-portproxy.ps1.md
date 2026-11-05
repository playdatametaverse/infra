# test-portproxy.ps1

소스: `srcs/set-up/windows-portproxy/test-portproxy.ps1`.

- `srcs/set-up/windows-portproxy/test-portproxy.ps1::Assert-ProxyTest`: 조건 검사 및 통과 수 누적.
- `srcs/set-up/windows-portproxy/test-portproxy.ps1::Assert-ProxyThrows`: 예상 오류 내용 검사.

실행 스크립트를 dot-source해 설정 검증·계획 계산을 검사한다. 네이티브 호출을 대체해 중지된 WSL에서 Linux 명령이 실행되지 않는지 확인한다. Apply 테스트는 호스트·규칙 저장소·수신자·목적지 연결을 모두 메모리 모형으로 바꾼다.

노드/IP/포트 대응, 잘못된 설정, 중복 포트, 미정 서비스, 신규·동일·IP 갱신·충돌, Check 무변경, 전체 사전 검사, 반복 적용, 저장 검증 실패를 포함한다. 설정만으로 노드·서비스 확장, 80/443 유지, 실행 중 WSL IP 변경 중단도 확인한다. 2026-11-04 PowerShell 5.1·7 각각 41개 검사 통과. 임시 JSON만 만들고 해당 파일을 정리한다. 원격 접속·실제 portproxy 변경은 하지 않는다.
