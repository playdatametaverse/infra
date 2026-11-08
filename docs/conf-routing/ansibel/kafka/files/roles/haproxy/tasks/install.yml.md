# roles/haproxy/tasks/install.yml

HAProxy 소스 설치의 파일별 라우팅 문서다.

- 대응 소스: `srcs/ansible/roles/haproxy/tasks/install.yml`
- [소스 파일](../../../../../../../../srcs/ansible/roles/haproxy/tasks/install.yml) · [묶음 README](../../../../README.md)

## 역할

고정한 공식 HAProxy 소스를 검증·빌드하고 전용 경로에 설치한다.

## 입력·기본값

검증한 버전·SHA256·다운로드 URL·설치 경로·서비스 계정, 빌드 병렬 수 2.

## 처리와 연결

사용자·디렉터리를 준비한다. 바이너리가 없을 때만 build-essential·ca-certificates 설치, SHA256 검증 다운로드, 압축 해제, linux-glibc 빌드와 바이너리 배치를 수행한다. 마지막에 실제 실행 파일의 버전을 대조한다.

## 확인할 조건

validate·inspect 완료 후 호출한다. TLS·PCRE·Lua를 빌드하지 않는다. OS 기본 HAProxy 패키지를 설치하거나 기존 설정을 덮어쓰지 않는다. 이미 설치된 바이너리는 요청 버전과 일치해야 한다.
