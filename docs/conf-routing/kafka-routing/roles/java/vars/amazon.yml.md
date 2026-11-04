# roles/java/vars/amazon.yml

Amazon Linux Java 패키지 변수의 파일별 라우팅 문서다.

- 대응 소스: `srcs/ansible/roles/java/vars/amazon.yml`
- [원본 파일](../../../../../../srcs/ansible/roles/java/vars/amazon.yml) · [전체 파일 지도](../../../../kafka-files.md)

## 역할

Amazon Linux에서 설치할 Corretto 패키지를 지정한다.

## 입력·기본값

`java_package: java-17-amazon-corretto-headless`다.

## 처리와 연결

Java 역할이 distribution 값 amazon에 대응해 불러오며 pkg 역할의 DNF 설치 분기로 전달한다.

## 확인할 조건

Amazon Linux 2023 기본 저장소를 전제로 한 원본 설정이다. APT 저장소 변수는 제공하지 않는다.

이 문서는 파일 내용을 기준으로 작성했다. 실제 설치·운영 성공 여부는 [검증 기록](../../../../kafka-validation.md)의 범위와 구분한다.

