# roles/pkg/tasks/apt_repo.yml

APT 저장소 등록 작업의 파일별 라우팅 문서다.

- 대응 소스: `srcs/ansible/roles/pkg/tasks/apt_repo.yml`
- [원본 파일](../../../../../../../../srcs/ansible/roles/pkg/tasks/apt_repo.yml) · [전체 파일 지도](../../../../../../../ansinle/kafka-files.md)

## 역할

APT 저장소 서명 키와 deb822 형식의 .sources 파일을 준비한다.

## 입력·기본값

호출 역할에서 `apt_repo_name`, `apt_repo_uri`, `apt_repo_suite`, `apt_repo_components`, `apt_repo_key_url`을 전달한다.

## 처리와 연결

키 디렉터리 생성 → 키 파일 존재 검사 → 없을 때만 get_url로 다운로드 → `/etc/apt/sources.list.d/<이름>.sources` 작성 순서다. Signed-By로 `/etc/apt/keyrings/<이름>.asc`를 지정한다.

## 확인할 조건

기존 키가 있으면 자동 갱신·재다운로드하지 않는다. 키 지문 핀 검사는 없다. 저장소 등록만 하며 패키지 설치는 install.yml이 맡는다.

이 문서는 파일 내용을 기준으로 작성했다. 실제 설치·운영 성공 여부는 [검증 기록](../../../../../../../ansinle/kafka-validation.md)의 범위와 구분한다.


## 묶음 안내

[Kafka 라우팅 README](../../../../README.md)
