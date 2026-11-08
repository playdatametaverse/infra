# spark/bronze.yaml

[소스](../../../../../srcs/aws/spark/bronze.yaml) · [AWS 목록](../../README.md) · [검증 기록](../../../../aws/spark-validation.md)

수동 SparkApplication step2-bronze다. Kafka 세 중계 주소·source-cluster·실제 시작 offset JSON·앱 digest를 입력해야 한다. S3의 apps/v1/bronze.py를 실행하며 gen-001 데이터 경로를 사용한다. 최초 Executor 1개, 동적 확장·자동 재시도는 끄고 동일 단계 Executor의 노드 분산을 강제한다. Driver·Executor는 ConfigMap·Secret 환경을 공유한다.

현재 미정 입력을 포함한 배포 전 템플릿이며 실제 이미지 다운로드·Kafka·S3·Pod 실행은 검증하지 않았다.
