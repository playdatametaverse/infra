# roles/kafka/templates/log4j2.yaml.j2

Kafka 로그 설정의 파일별 라우팅 문서다.

- 대응 소스: `srcs/ansible/roles/kafka/templates/log4j2.yaml.j2`
- [원본 파일](../../../../../../../../srcs/ansible/roles/kafka/templates/log4j2.yaml.j2) · [전체 파일 지도](../../../../../../../ansinle/kafka-files.md)

## 역할

Kafka INFO 로그를 단일 File appender에 기록한다.

## 입력·기본값

서비스에서 전달한 `kafka.logs.dir` 시스템 속성을 사용해 `${sys:kafka.logs.dir}/server.log`에 기록한다.

## 처리와 연결

`tasks/main.yml`이 설정 디렉터리의 log4j2.yaml에 배포하고 systemd unit이 해당 파일 경로를 Kafka에 전달한다.

## 확인할 조건

RollingFile이나 자체 회전 정책이 없다. 원본은 별도 monitoring/logrotate를 전제로 하며 이번 가져오기에는 해당 역할이 없다.

이 문서는 파일 내용을 기준으로 작성했다. 실제 설치·운영 성공 여부는 [검증 기록](../../../../../../../ansinle/kafka-validation.md)의 범위와 구분한다.


## 묶음 안내

[Kafka 라우팅 README](../../../../README.md)
