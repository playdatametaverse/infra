# 기존 Spark 코드의 AWS 배포

기준은 WSL `/home/playdata/projects/metaverse-spark`, `feat/15` 커밋 `c0d9d3f9436e6fd66658fa3392c94cf3398657ee`의 `pipeline/Step2/implementation/`이다. 원본 Dockerfile·run.py·처리 코드·로컬 render.py는 수정하지 않는다. 이 폴더는 AWS용 배포 설정만 추가한다.

**현재는 배포 전 템플릿이다.** 이미지 digest·Kafka 입력 정보가 미정이므로 `REPLACE_`가 남아 있다. 로컬 검사와 실제 AWS 실행 성공을 구분한다. [검증 기록](../../../docs/aws/spark-validation.md)을 참고한다. Kubernetes/EC2 생성, 자동 예약, OIDC, 사이드카·Loki, Prometheus 수집 서버·터널은 포함하지 않는다.

## 파일과 실행 구조

| 파일 | 역할 |
| --- | --- |
| `base.yaml` | step2 namespace·AWS 환경 ConfigMap·Spark 서비스 계정·RBAC |
| `operator-values.yaml` | Kubeflow Spark Operator 2.3.0 전용 이미지·수동 Secret 참조·워커 배치 |
| `bronze.yaml` | Kafka → Bronze, 최초 offset 경계를 명시하는 수동 SparkApplication |
| `silver.yaml` | Bronze → Silver·error |
| `gold.yaml` | Silver → Gold |

Driver와 Executor는 같은 앱 이미지를 사용한다. Operator는 기존 `Dockerfile.operator`로 별도 빌드한다. 공식 Operator 기본 이미지의 Spark 4.0 런타임 대신 앱의 Spark 4.2.0 런타임을 복사하는 기존 방식이다. 공식 기본 이미지와 동일한 검증 범위라고 주장하지 않는다.

모든 Pod는 `metaverse.io/spark-worker=true` 노드에만 배치한다. 최초 Executor 수는 1이고, 성공 후 세 YAML의 `executor.instances`를 3으로 바꾼다. 필수 Pod anti-affinity로 동일 단계의 Executor를 노드별로 분산한다. Driver 요청 CPU는 500m, Executor는 1 CPU이며 각각 JVM 메모리 2g + overhead 512m로 시작한다. 워커 3대에 Driver와 Executor 3개가 함께 배치될 자원을 고려한 초기값이며 부하 검증 결과가 아니다. 세 단계를 동시에 실행하지 않는다.

## 1. 이미지 준비 — Docker가 있는 빌드 머신

저장소는 `seonghyeonjo2/metaverse`, 앱 태그는 `spark-v1`, Operator 태그는 `spark-operator-v1`을 사용한다. 이미지 이름은 같아도 서로 다른 두 이미지다. 기존 Dockerfile의 base image는 **실제 registry digest**를 확인해 입력한다. 동일한 소스로 두 이미지를 빌드하고, 결과 앱 digest를 Operator 빌드에 사용한다.

```bash
cd /home/playdata/projects/metaverse-spark/pipeline/Step2/implementation
git status --short
docker login --username seonghyeonjo2
read -r -p 'Spark base image@sha256 (Spark 4.2.0/Scala 2.13/Java 17/Python3): ' SPARK_BASE_IMAGE
docker build --build-arg SPARK_BASE_IMAGE="$SPARK_BASE_IMAGE" \
  -f docker/Dockerfile -t seonghyeonjo2/metaverse:spark-v1 .
docker push seonghyeonjo2/metaverse:spark-v1
docker buildx imagetools inspect seonghyeonjo2/metaverse:spark-v1
# 위 결과의 registry digest를 사용한다. 로컬 image ID가 아니다.
read -r -p '앱 전체 주소 docker.io/seonghyeonjo2/metaverse:spark-v1@sha256:...: ' STEP2_APP_IMAGE
export STEP2_APP_IMAGE
read -r -p 'Operator 2.3.0 base image@sha256: ' OPERATOR_BASE_IMAGE
docker build --build-arg STEP2_APP_IMAGE="$STEP2_APP_IMAGE" \
  --build-arg OPERATOR_BASE_IMAGE="$OPERATOR_BASE_IMAGE" \
  -f docker/Dockerfile.operator -t seonghyeonjo2/metaverse:spark-operator-v1 .
docker push seonghyeonjo2/metaverse:spark-operator-v1
docker buildx imagetools inspect seonghyeonjo2/metaverse:spark-operator-v1
```

각 명령이 성공했을 때 다음 명령으로 넘어간다. AWS 노드가 amd64이므로 이미지도 linux/amd64를 포함해야 한다. 비공개 Docker Hub PAT·AWS 키는 코드·이미지·채팅에 넣지 않는다.

## 2. S3 실행 파일 — 생성은 코드로, 첫 업로드는 수동

`provision_local.py`는 RustFS endpoint만 허용하므로 AWS에서 실행하지 않는다. 아래 명령은 **빌드된 앱 이미지**에서 원본 run.py와 manifest 정보를 추출하며 AWS에는 요청하지 않는다. 이미지 안의 Python 코드는 변경하지 않는다. Docker가 있는 빌드 머신의 Bash에서 실행한다.

```bash
(
  set -euo pipefail
  : "${STEP2_APP_IMAGE:?앱의 실제 registry digest 주소를 먼저 입력하세요}"
  case "$STEP2_APP_IMAGE" in *@sha256:*) ;; *) exit 1 ;; esac
  release_dir="$(mktemp -d "$HOME/metaverse-release-v1.XXXXXX")"
  docker run --rm --entrypoint cat "$STEP2_APP_IMAGE" /opt/step2/run.py > "$release_dir/bronze.py"
  cp "$release_dir/bronze.py" "$release_dir/silver.py"
  cp "$release_dir/bronze.py" "$release_dir/gold.py"
  docker run --rm -i -e STEP2_APP_IMAGE --entrypoint python3 "$STEP2_APP_IMAGE" - <<'PY' > "$release_dir/release.json"
import hashlib, json, os, re
from pathlib import Path
from pipeline.settings import load_settings, source_hash
from pipeline.state import canonical
image = os.environ['STEP2_APP_IMAGE']
assert re.fullmatch(r'docker.io/seonghyeonjo2/metaverse:spark-v1@sha256:[0-9a-f]{64}', image)
root = Path('/opt/step2')
settings = load_settings(['smoke', '--root', 's3a://metaverse-data-541308265856/pipeline',
                         '--generation', 'gen-001', '--release', 'v1', '--source-cluster', 'release-preparation'])
manifest = {'release': 'v1', 'image': image, 'source_sha256': source_hash(),
            'contract_sha256': settings.contract_hash,
            'entrypoint_sha256': hashlib.sha256((root/'run.py').read_bytes()).hexdigest(),
            'versions': json.loads((root/'config/versions.json').read_text())}
print(canonical(manifest))
PY
  sha256sum "$release_dir/bronze.py" "$release_dir/silver.py" "$release_dir/gold.py"
  printf '수동 업로드할 폴더: %s\n' "$release_dir"
)
```

S3 콘솔에서 **PC 배포 사용자**로 `metaverse-data-541308265856` → `apps/v1/`에 위 네 파일을 업로드한다. `bronze.py`, `silver.py`, `gold.py`의 해시는 같아야 한다. `release.json`은 직접 편집하지 않는다. Spark 사용자 키는 `apps/v1/` 읽기 전용이다.

같은 이름의 객체가 이미 있으면 먼저 다운로드해 바이트/해시를 비교한다. 다른 내용이면 덮어쓰지 말고 새 release와 필요한 IAM 경로를 준비한다. 코드·입력 계약이 달라지면 기존 generation/checkpoint도 무조건 재사용하지 않는다. 이 안내는 S3 버킷 생성·삭제를 수행하지 않는다.

## 3. Kubernetes 준비와 수동 키 등록 — 마스터 Bash

Terraform → Ansible Kubernetes 설치가 끝난 뒤 실행한다. 이 폴더를 마스터에 복사하고 그 위치에서 명령을 실행한다. `ubuntu`용 kubeconfig가 없으면 먼저 관리자 kubeconfig를 사용할 수 있게 준비해야 한다.

```bash
kubectl config current-context
kubectl get nodes -o wide
kubectl label node worker-1 worker-2 worker-3 metaverse.io/spark-worker=true --overwrite
kubectl apply -f base.yaml
```

실제 노드 이름이 다르면 `get nodes` 결과와 대조해 워커 3대만 지정한다. 마스터에는 이 라벨을 붙이지 않는다. 다음 블록은 키를 화면·명령행 인자에 표시하지 않고 임시 파일에서 Secret을 만든 후 정리한다. 키는 Kubernetes Secret에 보관되며 이것이 암호화 저장을 자동 보장하지는 않는다. 로그 추적을 끈 독립 subshell에서 실행한다.

```bash
(
  set +x
  set +a
  set -euo pipefail
  umask 077
  secret_dir="$(mktemp -d)"
  trap 'rm -f -- "$secret_dir/aws.env"; rmdir -- "$secret_dir"' EXIT
  read -r -s -p 'Spark Access Key ID: ' spark_access; printf '\n'
  read -r -s -p 'Spark Secret Access Key: ' spark_secret; printf '\n'
  test -n "$spark_access" && test -n "$spark_secret"
  printf 'AWS_ACCESS_KEY_ID=%s\nAWS_SECRET_ACCESS_KEY=%s\n' "$spark_access" "$spark_secret" > "$secret_dir/aws.env"
  unset spark_access spark_secret
  kubectl -n step2 create secret generic step2-s3 --from-env-file="$secret_dir/aws.env" \
    --dry-run=client -o yaml | kubectl apply --server-side -f -
)
```

Docker Hub 다운로드 전용 PAT로 이미지 pull Secret도 같은 namespace에 만든다. 마스터의 기존 Docker 로그인 설정은 덮어쓰지 않는다.

```bash
(
  set +x
  set +a
  set -euo pipefail
  umask 077
  registry_dir="$(mktemp -d)"
  trap 'rm -f -- "$registry_dir/config.json"; rmdir -- "$registry_dir"' EXIT
  read -r -s -p 'Docker Hub pull PAT (seonghyeonjo2): ' hub_pat; printf '\n'
  printf '%s' "$hub_pat" | docker --config "$registry_dir" login --username seonghyeonjo2 --password-stdin
  unset hub_pat
  kubectl -n step2 create secret generic dockerhub-registry \
    --type=kubernetes.io/dockerconfigjson --from-file=.dockerconfigjson="$registry_dir/config.json" \
    --dry-run=client -o yaml | kubectl apply --server-side -f -
)
kubectl -n step2 get secret step2-s3 dockerhub-registry
```

Secret 등록은 클러스터 재생성 시 다시 한다. 일반적인 Pod 재생성·노드 재부팅에는 매번 입력하지 않는다. 환경변수로 받은 키를 교체했다면 실행 중인 Operator와 다음 Spark Pod에도 새 값을 반영해야 한다.

## 4. 실제 값 입력과 Operator 설치

템플릿은 보존하고 `.local/` 사본에서 수정한다. 로컬 사본은 Git 제외다.

```bash
mkdir -p .local
cp operator-values.yaml bronze.yaml silver.yaml gold.yaml .local/
```

| 입력 | 위치·기준 |
| --- | --- |
| `REPLACE_APP_DIGEST` | 세 작업 YAML에 같은 실제 앱 digest의 64자리 hex |
| `REPLACE_OPERATOR_DIGEST` | operator-values.yaml에 실제 전용 Operator digest |
| `REPLACE_SOURCE_CLUSTER` | 세 작업에서 동일한 실제 Kafka 원천 식별자. 나중에 임의 변경하지 않음 |
| `REPLACE_BASTION_PRIVATE_IP` | 새 Terraform 출력의 배스천 사설 IP. 포트는 19092·19093·19094 |
| `REPLACE_EXPLICIT_OFFSETS_JSON` | 아래 세 토픽의 실제 파티션별 시작 offset JSON |

**기존 이미지의 기본 시험 계약**은 `step1.events.board_created`, `step1.events.board_read`, `step1.errors`다. 토픽 이름뿐 아니라 이벤트 형식도 맞아야 한다. PostgreSQL Debezium 원문을 이 계약과 같다고 가정하지 않는다. 현재 Kafka 정보는 미확정이다. 세 토픽을 모두 포함한 실제 숫자 offset 경계로 기존 코드의 `load_settings` 검사를 통과해야 한다. `earliest` 또는 `--fresh-json-topics`를 임의로 넣지 않는다. 입력 정보가 다르면 원본 Spark 코드를 몰래 바꾸지 않고 먼저 합의한다.

```bash
# REPLACE가 하나라도 남아 있으면 중단한다. 전체 폴더 apply는 하지 않는다.
if grep -n 'REPLACE_' .local/*.yaml; then
  echo '실제 이미지·Kafka 입력 값을 먼저 채우세요.'
else
  echo '값 입력 완료. 다음 Helm 검증 단계로 진행하세요.'
fi
```

Helm 3와 Git이 설치된 마스터에서 공식 v2.3.0 태그의 고정 commit을 사용한다. 이번 로컬 확인에서는 릴리스 tgz의 해시가 Helm 저장소 index와 달라, 패키지를 배포하지 않고 **공식 Git 태그 소스**를 검증 대상으로 사용했다. 아래도 동일 소스 경로를 따른다. 기존 `.local/operator-source`가 있으면 다시 clone하거나 덮어쓰지 말고 commit을 먼저 확인한다.

```bash
git clone --depth 1 --branch v2.3.0 https://github.com/kubeflow/spark-operator.git .local/operator-source
git -C .local/operator-source rev-parse HEAD
# 기대값: 85f696290db7ab8e4f16a23b50d8de6c7ec5aeef
helm lint .local/operator-source/charts/spark-operator-chart -f .local/operator-values.yaml
helm template metaverse-spark .local/operator-source/charts/spark-operator-chart \
  --namespace step2 -f .local/operator-values.yaml > .local/operator-rendered.yaml
helm upgrade --install metaverse-spark .local/operator-source/charts/spark-operator-chart \
  --namespace step2 -f .local/operator-values.yaml --wait --timeout 10m
kubectl -n step2 get deployments,pods,services
```

`REPLACE_` 확인·commit 확인·lint·렌더링 검토가 성공한 뒤에만 install 명령을 실행한다. webhook은 Pod 네트워크에서 사용하며 외부 NodePort·LoadBalancer로 공개하지 않는다. 실제 Calico 경로에서 API 서버 → webhook 접근과 Pod 변경 기능은 서버 dry-run/실행으로 확인한다. 기존 Kubernetes의 CRD/Operator가 있으면 버전·소유권을 먼저 확인하고 이 신규 설치 절차로 덮어쓰지 않는다. Operator 내부 지표 노출은 켜지만 `.206` Prometheus 수집 경로 설치를 의미하지 않는다.

## 5. 수동 실행과 검증

먼저 Kafka 3대 Metadata 광고 주소가 모두 배스천의 해당 포트인지, 홈서버 WireGuard·Kafka AWS listener가 준비됐는지 확인한다. S3는 워커 Gateway Endpoint로 접근하고 해당 endpoint 정책도 이 데이터 버킷을 허용해야 한다. AWS의 키·IAM 정책·버킷 정책·endpoint 정책은 함께 평가된다. 이 YAML은 IAM 권한을 생성하지 않는다.

```bash
kubectl apply --dry-run=server -f .local/bronze.yaml
kubectl apply --dry-run=server -f .local/silver.yaml
kubectl apply --dry-run=server -f .local/gold.yaml

kubectl apply -f .local/bronze.yaml
kubectl -n step2 wait --for=jsonpath='{.status.applicationState.state}'=COMPLETED sparkapplication/step2-bronze --timeout=20m
# Bronze 결과·정상 종료를 확인한 뒤 다음 단계만 실행한다.
kubectl apply -f .local/silver.yaml
kubectl -n step2 wait --for=jsonpath='{.status.applicationState.state}'=COMPLETED sparkapplication/step2-silver --timeout=20m
# Silver 결과·정상 종료를 확인한 뒤 실행한다.
kubectl apply -f .local/gold.yaml
kubectl -n step2 wait --for=jsonpath='{.status.applicationState.state}'=COMPLETED sparkapplication/step2-gold --timeout=20m

kubectl -n step2 get sparkapplications
kubectl -n step2 get pods -o wide
```

각 명령이 성공해야 다음으로 진행한다. FAILED·timeout이면 다음 작업을 실행하지 말고 해당 Driver 로그·Operator 로그·Pod Events를 확인한다. `kubectl -n step2 logs <Driver-Pod명>`의 최종 JSON에서 `no_committed_input_table`이 나오면 실제 처리가 완료된 것이 아니다. S3 tables/gen-001 아래 Bronze·Silver·error·Gold 내용과 입력 건수·예상 결과를 대조한다. checkpoints/gen-001과 state/gen-001은 보존한다.

동일 YAML을 다시 apply하는 것만으로 완료 작업이 다시 실행되는 것은 아니다. 종료·결과·로그를 확인한 뒤 해당 SparkApplication 하나를 삭제하고 같은 YAML을 생성하면 다시 제출할 수 있다. 실행 중에는 삭제하지 않는다. SparkApplication 삭제가 관련 Pod를 제거하므로 필요한 로그는 먼저 보관한다. S3 checkpoint는 삭제하지 않으며 같은 입력 조건과 generation으로 복구 시험한다.

Executor 1개 검증 후 세 파일의 `executor.instances`를 3으로 바꾸고 순차 실행을 반복한다. 3개 Executor가 각각 다른 워커에 배치되고 Driver도 정상 실행되는지 확인한다. 데이터 파티션 수에 따라 Executor 3개가 모두 같은 양의 일을 하지는 않는다.

Prometheus의 EC2·Pod 지표는 별도 모니터링 구성에서 수집한다. Spark 처리량 노출·짧은 AvailableNow 작업의 수집 누락 처리, 사이드카·Loki, 예약 실행은 후속이다. 모든 정적 검사가 통과해도 실제 Kafka 입력·S3 읽기/쓰기·Kubernetes 실행 성공을 대신하지 않는다.

## 참고

- [Spark Operator 사용자 안내](https://kubeflow.github.io/spark-operator/docs/user-guide.html)
- [고정 Operator chart 소스](https://github.com/kubeflow/spark-operator/tree/85f696290db7ab8e4f16a23b50d8de6c7ec5aeef/charts/spark-operator-chart)
- [원본 Spark 코드](https://github.com/playdatametaverse/playdatametaverse/tree/c0d9d3f9436e6fd66658fa3392c94cf3398657ee/pipeline/Step2/implementation)
