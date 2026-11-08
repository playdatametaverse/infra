# AWS 구성

[통합 README](../../README.md) · [홈서버 README](../home-server/README.md) · [전체 구성 계획](../architecture.md)

AWS Ubuntu 환경의 Nginx·배스천·Kubernetes·Spark와 S3 구성안이다. 현재 EC2는 9대 구성이며 전체 사양·배치·연결 방식은 최종 확정 전이다. 이 문서는 AWS 자원 생성이나 배포 완료 기록이 아니다.

## 구성안

| 역할 | EC2 수량 | 상태 |
| --- | ---: | --- |
| Nginx | 1 | `t3.medium` 구성안, 도메인·API 요청 분기 |
| 별도 배스천 | 1 | Nginx와 다른 EC2, AWS 서버 관리 접속 |
| Kubernetes 마스터 | 1 | 사양 미정 |
| Kubernetes 워커 | 3 | 사양 미정 |
| 별도 Spark 클러스터 | 3 | 마스터·워커와 별도의 EC2, 사양 미정 |
| 합계 | **9** | 최종 배포 확정 전 |

Kubernetes 마스터 1대·워커 3대·별도 Spark 3대가 합계 7대다. Kubernetes와 Spark 노드 사이의 상세 실행·제어 관계는 미정이다.

S3는 EC2 안에 설치하는 디스크가 아닌 별도 저장 서비스이며 EC2 수량에 포함하지 않는다. Bronze·Silver·Gold를 모두 S3에 저장한다. 버킷·경로 구분은 아직 정하지 않았다.

## 요청과 데이터 처리

- bootcamp·광고 도메인 요청을 Nginx에서 받고, 도메인·API에 따라 홈서버의 이동·서비스·광고 서버로 분기해 요청·응답을 전달한다.
- Spark와 홈서버 Kafka는 양방향으로 데이터를 주고받는다.
- Spark가 Kafka 데이터를 받아 S3 Bronze에 저장한다. Kafka가 S3에 직접 적재하지 않는다.
- Spark가 일정 주기로 S3 Bronze를 읽고 가공해 Silver에 저장하고, Silver를 읽고 가공해 Gold에 저장한다. 실제 주기는 미정이다.
- 별도 배스천은 AWS 서버 전체에 관리 접속할 수 있도록 한다. S3 조회·다운로드·업로드 권한도 부여할 계획이지만, 평소 파일 작업 흐름에는 포함하지 않는다.
- 홈서버의 Prometheus·Grafana·Jenkins PC는 배스천을 포함한 AWS 서버 전체와 통신해야 한다. S3 모니터링 포함 여부는 미정이다.

AWS와 홈서버 사이의 실제 연결 경로·접근 주소는 추가 확인 대상이다.

## PostgreSQL 독립 구축 대안

필요하면 PostgreSQL만 AWS에 별도 클러스터로 구축할 수 있게 한다. 홈서버와 AWS를 하나의 클러스터로 묶지 않으며, Kafka의 AWS 이전은 이 대안에 포함하지 않는다.

AWS PostgreSQL Ansible은 PostgreSQL 3노드·etcd 3멤버·HAProxy를 사용하는 예시 inventory를 제공하며 기본 예시에서는 같은 EC2 3대에 배치한다. 실제 EC2 선택·사양·사설 IP는 미정이고 위 EC2 9대 구성안에는 포함하지 않았다. 기존 데이터 이전 방법과 두 환경의 동시 사용 여부도 아직 정하지 않았다.

## 포트와 접속

AWS Ubuntu에서는 서비스 자체의 수신 포트를 기존 기준값보다 5 높게 설정한다. HTTP `80`·HTTPS `443`은 유지한다. 홈서버의 Windows → WSL 포트 프록시 방식은 사용하지 않는다.

| 서비스 예시 | AWS 수신 포트 |
| --- | ---: |
| SSH | 27 |
| Nginx HTTP·HTTPS | 80·443 |
| PostgreSQL을 구축하는 경우 | 5437 |

Kubernetes와 PostgreSQL 구성요소별 번호는 [포트 구성](../security/ports.md)을 참고한다. Spark 포트는 실행 방식과 함께 추가 확인한다. 번호 배정만으로 해당 서비스를 인터넷에 공개하지 않는다.

## Ansible 구성 계획

AWS용 Ansible은 홈서버용과 독립된 구성으로 둔다. Spark는 AWS 전용 구축 대상으로 다루며, 현재 우선 작업인 홈서버 Kafka·PostgreSQL 구축과 분리한다.

PostgreSQL의 공통 설치·클러스터 구성 로직은 재사용하고, AWS 대상 사설 IP·SSH 접속 정보·수신 및 접속 안내 주소·포트·데이터 경로는 환경 설정으로 받는다. 역할 내부에 특정 IP나 Kafka와의 동일 장비 배치를 강제하지 않는다.

`srcs/ansible/aws/postgresql.yml`과 공통 PostgreSQL·Patroni·etcd·HAProxy 역할을 작성했다. [AWS 실행 안내](../../srcs/ansible/aws/README.md)를 따라 주소·인증·허용 대역을 지정한다. AWS 자원 생성·SSH 포트 변경·보안 그룹 생성과 Nginx·Spark·Kubernetes 구축 코드는 이번 PostgreSQL 실행 파일에 포함하지 않는다. 실제 EC2 배포는 수행하지 않았다.

## 추가 확인할 내용

- AWS 리전·네트워크 배치·EC2 사양·사설 IP·구매 방식·실행시간.
- Nginx의 실제 도메인과 API별 분기 조건, 홈서버 연결 방식.
- Kubernetes와 별도 Spark 노드의 실행 관계, Spark 작업 주기·포트.
- S3 버킷·경로·저장량·보존기간·권한과 모니터링 포함 여부.
- 배스천·모니터링·Jenkins 및 서비스별 계정·인증·허용 범위.
- PostgreSQL AWS 대안의 실제 사용 여부와 세부 클러스터 설정.

비용 문서의 기존 항목·계산식은 미확정 참고다. 위 입력값을 확인하기 전에는 사용량이나 금액을 임의로 계산하지 않는다.

## 관련 문서

- [포트 구성](../security/ports.md)
- [방화벽 규칙](../security/firewall-rules.md)
- [보안 규칙](../security/security-rules.md)
- [비용 구성](../cost-plan.md)
