# roles/java/vars/ubuntu.yml

Ubuntu Java 패키지 변수의 파일별 라우팅 문서다.

- 대응 소스: `srcs/ansible/roles/java/vars/ubuntu.yml`
- [원본 파일](../../../../../../srcs/ansible/roles/java/vars/ubuntu.yml) · [전체 파일 지도](../../../../kafka-files.md)

## 역할

Ubuntu의 Corretto 패키지와 APT 저장소 정보를 제공한다.

## 입력·기본값

패키지 `java-17-amazon-corretto-jdk`, 저장소 이름 `corretto`, URI `https://apt.corretto.aws`, suite `stable`, component `main`, 키 URL `https://apt.corretto.aws/corretto.key`다.

## 처리와 연결

Java 작업이 OS 변수로 불러온 뒤 pkg 역할에 저장소·패키지 값을 전달한다.

## 확인할 조건

외부 저장소와 서명 키 다운로드 경로가 필요하다. 파일에 선언된 주소가 현재 접근 가능한지는 원격 설치와 별개로 검증해야 한다.

이 문서는 파일 내용을 기준으로 작성했다. 실제 설치·운영 성공 여부는 [검증 기록](../../../../kafka-validation.md)의 범위와 구분한다.

