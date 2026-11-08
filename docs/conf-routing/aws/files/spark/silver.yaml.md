# spark/silver.yaml

[소스](../../../../../srcs/aws/spark/silver.yaml) · [AWS 목록](../../README.md) · [검증 기록](../../../../aws/spark-validation.md)

수동 SparkApplication step2-silver다. S3의 apps/v1/silver.py로 Bronze를 읽어 Silver·error를 처리한다. source-cluster·앱 digest를 입력하며 S3·서비스 계정·자원·워커 배치·Secret은 Bronze와 동일 기준이다. Kafka offset 인자는 없다. Bronze 완료 후 제출하며 최초 Executor 1개다.

현재 미정 입력을 포함한 배포 전 템플릿이며 실제 이미지 다운로드·Kafka·S3·Pod 실행은 검증하지 않았다.
