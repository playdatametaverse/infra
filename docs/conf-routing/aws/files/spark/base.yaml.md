# spark/base.yaml

[소스](../../../../../srcs/aws/spark/base.yaml) · [AWS 목록](../../README.md) · [검증 기록](../../../../aws/spark-validation.md)

step2 Namespace, S3 endpoint·서울 리전·PYTHONPATH·TZ ConfigMap, step2-spark ServiceAccount와 namespace 범위 Role/RoleBinding을 생성한다. 서비스 계정은 dockerhub-registry를 참조한다. Secret 값이나 IAM 정책은 만들지 않는다.

현재 미정 입력을 포함한 배포 전 템플릿이며 실제 이미지 다운로드·Kafka·S3·Pod 실행은 검증하지 않았다.
