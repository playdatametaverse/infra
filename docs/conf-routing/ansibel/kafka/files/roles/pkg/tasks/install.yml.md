# roles/pkg/tasks/install.yml

공통 패키지 설치 작업의 파일별 라우팅 문서다.

- 대응 소스: `srcs/ansible/roles/pkg/tasks/install.yml`
- [원본 파일](../../../../../../../../srcs/ansible/roles/pkg/tasks/install.yml) · [전체 파일 지도](../../../../../../../ansinle/kafka-files.md)

## 역할

이미 설치된 패키지를 제외하고 APT 또는 DNF로 필요한 패키지를 설치한다.

## 입력·기본값

호출자가 `pkg_names` 목록을 전달한다. package_facts로 수집한 패키지 이름과 비교해 `pkg_missing`을 만든다.

## 처리와 연결

RedHat 계열이면 DNF, Debian 계열이면 APT를 사용한다. APT는 목록을 갱신하고 잠금을 최대 300초 기다리며 `DEBIAN_FRONTEND=noninteractive`, `NEEDRESTART_MODE=l`을 설정한다.

## 확인할 조건

이미 설치된 이름은 버전이 달라도 설치 대상에서 제외된다. 이 작업은 업그레이드나 원하는 정확한 버전 일치를 보장하지 않는다.

이 문서는 파일 내용을 기준으로 작성했다. 실제 설치·운영 성공 여부는 [검증 기록](../../../../../../../ansinle/kafka-validation.md)의 범위와 구분한다.


## 묶음 안내

[Kafka 라우팅 README](../../../../README.md)
