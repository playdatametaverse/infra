# spark/operator-values.yaml

[소스](../../../../../srcs/aws/spark/operator-values.yaml) · [AWS 목록](../../README.md) · [검증 기록](../../../../aws/spark-validation.md)

공식 Spark Operator 2.3.0 chart용 values다. seonghyeonjo2/metaverse:spark-operator-v1의 실제 digest 입력이 필요하다. controller/webhook은 워커 라벨로 제한하고 자원 요청·상한을 지정한다. controller가 step2-aws·step2-s3 환경을 받는다. chart의 앱 RBAC 생성은 끄고 base.yaml을 사용한다. PodMonitor는 생성하지 않는다.

현재 미정 입력을 포함한 배포 전 템플릿이며 실제 이미지 다운로드·Kafka·S3·Pod 실행은 검증하지 않았다.
