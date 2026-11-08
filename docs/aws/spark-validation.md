# AWS Spark YAML 로컬 검증 — 2026-11-08

## 범위

`srcs/aws/spark/`의 6개 파일과 관련 안내·파일별 라우팅을 추가했다. 원본은 WSL `/home/playdata/projects/metaverse-spark`의 `feat/15`, `c0d9d3f9436e6fd66658fa3392c94cf3398657ee`이며 처리 코드·Dockerfile·run.py·기존 render.py는 수정하지 않았다. 이번 작업은 이미지 빌드·push, S3 업로드, AWS 변경, Kubernetes 접속·배포를 하지 않는다.

## 확인 근거

- 원본 jobs.py의 S3_ENDPOINT·AWS_DEFAULT_REGION·고정 키 provider, render.py의 서비스 계정·RBAC·Driver/Executor 환경·S3 진입점·전용 Operator 이미지를 대조했다.
- 원본 provision_local.py의 AWS endpoint 거부 조건을 확인했다. 원본 스크립트를 수정하거나 AWS에서 호출하지 않고 빌드 이미지의 run.py·source_hash·contract_hash·versions로 업로드 자료를 생성하도록 README에 안내했다.
- 실제 Kafka 정보는 미정이다. 기존 test-contract.json의 세 토픽·실제 offset 경계 필요성을 명시했다. 로컬 파서 검증은 별도의 가짜 source-cluster/배스천 주소/세 토픽의 파티션 0 offset 0을 사용하며 운영값으로 배포하지 않았다.
- 공식 Operator v2.3.0 태그의 commit `85f696290db7ab8e4f16a23b50d8de6c7ec5aeef`에서 SparkApplication CRD와 Helm chart를 확인했다. 세 작업 YAML을 JSON Schema로 검증하고 원본 `load_settings`로 실제 CLI 인자 해석을 검사했다. 모두 통과했다.
- Helm 3.19.0 바이너리는 공식 sha256sum 대조 후 로컬 임시 폴더에서 사용했다. chart lint 1개 통과, template 렌더링에서 controller/webhook 2개·워커 라벨·비공개 이미지 Secret·controller S3 환경 연결과 PodMonitor 미생성을 검사했다.
- README의 Bash 블록 9개를 bash -n으로 검사하고 내장 Python 예제를 AST로 파싱했다. 이미지 경로만 로컬 원본 경로로 대체한 검사에서 release manifest를 생성하여 원본 source_hash·contract_hash·versions와 대조했다. 실제 Docker 이미지에서 추출한 검증은 아니다. 새 문서 링크와 AWS 소스·라우팅 105쌍을 확인했고 원본 Spark Git 작업 트리는 계속 clean이다.
- 릴리스 tgz 다운로드 해시가 Helm index의 digest와 일치하지 않아 해당 패키지는 설치·사용하지 않았다. 위 공식 Git 태그 소스로 검증하고 사용자 설치 안내도 같은 고정 commit의 소스 chart를 사용한다.

## 구현 경계

- YAML은 image digest·source-cluster·Kafka 주소·offset에 REPLACE 입력을 포함한다. 원본 템플릿을 바로 실행 가능한 최종 운영 설정으로 표시하지 않는다.
- 기본 Executor 1개, 각 단계 수동 실행이다. 이후 3개로 확대할 때 Driver·Operator 자원과 실제 노드 분산·처리 결과를 확인한다. AvailableNow 종료 동작을 유지하고 무한 사이드카를 추가하지 않는다.
- 기존 S3 사용자 키를 Kubernetes Secret으로 등록하는 수동 절차다. 키 발급·IAM/버킷/endpoint 정책 변경·OIDC·Secret 암호화 저장 설정은 수행하지 않는다. PC의 S3 코드 업로드 인증과 Spark 데이터 권한은 별개다.
- 실제 이미지 build/pull, Operator의 Spark 4.2.0 제출, webhook·Calico 통신, Kafka Metadata·소비, S3A·Delta 읽기/쓰기, 결과 대사, checkpoint 복구, Prometheus 수집은 미검증이다. 기존 코드의 시험 계약에 PostgreSQL CDC 원문이 맞는지도 별도 확인한다.

검사 자료는 Git 제외 `srcs/aws/ansible/.local/spark-yaml-review/`에 보관한다. 변경 소스는 YAML이며 Python·PowerShell 원본 파일을 변경하지 않았다. 지정 routing-doc-sync 스킬/분석기는 현재 경로에 없어 이번 문서 내 Python 예제는 AST·실행 결과 대조로 확인하고 원본 Python 수정 검증으로 주장하지 않는다.
