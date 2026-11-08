# requirements.txt

컨트롤 노드 의존성의 파일별 라우팅 문서다.

- 대응 소스: `srcs/ansible/requirements.txt`
- [원본 파일](../../../../../srcs/ansible/requirements.txt) · [전체 파일 지도](../../../../ansinle/kafka-files.md)

## 역할

컨트롤 노드에 설치하는 Ansible 배포 패키지 버전을 고정한다.

## 입력·기본값

현재 선언은 `ansible==14.4.0` 한 항목이다.

## 처리와 연결

README의 가상환경에서 `pip install -r requirements.txt`로 설치한다. 가져오기 때 기존 WSL의 Ansible 14.4.0 / core 2.21.5 환경으로 문법·템플릿을 검사했다.

## 확인할 조건

대상 서버의 Java·Kafka를 설치하는 파일이 아니다. 새 환경의 패키지 다운로드는 별도 작업이며 이 파일만으로 모든 전이 의존성을 고정하지 않는다.

이 문서는 파일 내용을 기준으로 작성했다. 실제 설치·운영 성공 여부는 [검증 기록](../../../../ansinle/kafka-validation.md)의 범위와 구분한다.


## 묶음 안내

[Kafka 라우팅 README](../README.md)
