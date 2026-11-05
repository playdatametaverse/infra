# kafka.yml

기존 경로의 Kafka 실행 연결의 파일별 라우팅 문서다.

- 대응 소스: `srcs/ansible/kafka.yml`
- [소스 파일](../../../../../srcs/ansible/kafka.yml) · [묶음 README](../README.md) · [파일 지도](../../../../ansinle/kafka-files.md)

## 역할

기존 경로의 Kafka 실행 연결.

## 입력·기본값

home-server/kafka.yml.

## 처리와 연결

import_playbook으로 홈서버 Kafka 실행 절차를 불러온다.

## 확인할 조건

실제 설치·기동을 수행하는 진입점이다. 정적 확인에는 --syntax-check를 사용한다.

이 문서는 현재 파일의 동작을 설명하며 실제 서버 배포·장애 시험의 완료를 뜻하지 않는다.
