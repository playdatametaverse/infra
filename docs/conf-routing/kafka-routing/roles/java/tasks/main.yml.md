# roles/java/tasks/main.yml

Java 설치 작업의 파일별 라우팅 문서다.

- 대응 소스: `srcs/ansible/roles/java/tasks/main.yml`
- [원본 파일](../../../../../../srcs/ansible/roles/java/tasks/main.yml) · [전체 파일 지도](../../../../kafka-files.md)

## 역할

OS별 패키지 변수를 읽고 Corretto Java 17을 설치·검사한다.

## 입력·기본값

`ansible_facts['distribution']`, `os_family`, `java_package`, `java_apt_repo`, `java_home`을 사용한다.

## 처리와 연결

distribution 소문자 이름의 vars 파일 로드 → Debian 계열이면 `pkg/tasks/apt_repo.yml` 호출 → `pkg/tasks/install.yml` 호출 → java -version의 stderr에 `17.`이 있는지 검사한다.

## 확인할 조건

현재 OS vars는 ubuntu.yml과 amazon.yml 두 개다. 다른 배포판은 대응 파일 없이 지원된다고 볼 수 없다. 버전 검사는 Kafka와의 전체 호환성 검사가 아니다.

이 문서는 파일 내용을 기준으로 작성했다. 실제 설치·운영 성공 여부는 [검증 기록](../../../../kafka-validation.md)의 범위와 구분한다.

