# spark/README.md

[소스](../../../../../srcs/aws/spark/README.md) · [AWS 목록](../../README.md) · [검증 기록](../../../../aws/spark-validation.md)

기존 Spark c0d9d3f를 수정하지 않고 AWS에 배포하는 순서다. seonghyeonjo2/metaverse의 앱·Operator 이미지 빌드, 이미지에서 실행 파일·release.json 추출, S3 수동 업로드, Secret 수동 등록, 실제 입력 치환, 고정 Operator chart 설치 및 단계별 완료·복구 검증을 안내한다. 로컬 검사와 실제 배포를 구분한다. 원본 provision_local.py는 AWS에서 실행하지 않는다.

현재 미정 입력을 포함한 배포 전 템플릿이며 실제 이미지 다운로드·Kafka·S3·Pod 실행은 검증하지 않았다.
