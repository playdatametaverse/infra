#!/bin/bash

THRESHOLD=20
MAX_SCALE_IN=3
MIN_NODE_COUNT=1
REGION="ap-northeast-2"
SLACK_WEBHOOK_URL="https://hooks.slack.com/services/XXXX/XXXX/XXXX"  # 실제 Webhook URL로 교체하세요

# 삭제 대상에서 제외할 노드
EXCLUDED_NODES=(
  "ip-10-0-7-122"
  "ip-10-0-7-160"
  "ip-10-0-3-87"
)

echo "📉 스케일 인 체크 시작..."

mapfile -t ALL_NODES < <(kubectl get nodes --no-headers | awk '{print $1}')

TARGET_NODES=()
for node in "${ALL_NODES[@]}"; do
  skip=false
  for excluded in "${EXCLUDED_NODES[@]}"; do
    if [ "$node" == "$excluded" ]; then
      skip=true
      break
    fi
  done
  if ! $skip; then
    TARGET_NODES+=("$node")
  fi
done

if (( ${#TARGET_NODES[@]} <= MIN_NODE_COUNT )); then
  echo "⛔ 스케일 인 대상이 부족합니다. 현재 대상 노드 수: ${#TARGET_NODES[@]}"
  exit 0
fi

declare -A NODE_CPU_USAGE
declare -A NODE_MEM_USAGE
SCALE_IN_CANDIDATES=()

SLACK_MESSAGE="*📉 스케일 인 체크 결과 (THRESHOLD ${THRESHOLD}%)*\n"

for node in "${TARGET_NODES[@]}"; do
  usage=$(kubectl top node "$node" --no-headers)
  cpu=$(echo $usage | awk '{gsub("%", "", $3); print $3}')
  mem=$(echo $usage | awk '{gsub("%", "", $5); print $5}')

  NODE_CPU_USAGE["$node"]=$cpu
  NODE_MEM_USAGE["$node"]=$mem

  SLACK_MESSAGE+="• \`$node\`: CPU=${cpu}%, MEM=${mem}%\n"

  if [ "$cpu" -lt "$THRESHOLD" ] && [ "$mem" -lt "$THRESHOLD" ]; then
    SCALE_IN_CANDIDATES+=("$node")
  fi
done

if (( ${#SCALE_IN_CANDIDATES[@]} == 0 )); then
  echo "✅ [정상] 스케일 인 조건 미충족"
  curl -X POST -H 'Content-type: application/json' --data "{
    \"text\": \"${SLACK_MESSAGE}\n❎ 스케일 인 조건을 만족하는 노드가 없습니다.\"
  }" "$SLACK_WEBHOOK_URL"
  exit 0
fi

if (( ${#SCALE_IN_CANDIDATES[@]} > MAX_SCALE_IN )); then
  SCALE_IN_CANDIDATES=("${SCALE_IN_CANDIDATES[@]:0:$MAX_SCALE_IN}")
fi

SLACK_MESSAGE+="\n⚠️ 스케일 인 대상 노드: ${#SCALE_IN_CANDIDATES[@]}개 → 사용자가 승인 시 EC2 종료\n"
curl -X POST -H 'Content-type: application/json' --data "{
  \"text\": \"$SLACK_MESSAGE\"
}" "$SLACK_WEBHOOK_URL"

# 사용자 확인
echo ""
echo "스케일 인 대상 노드:"
for node in "${SCALE_IN_CANDIDATES[@]}"; do
  echo "  - $node (CPU=${NODE_CPU_USAGE[$node]}%, MEM=${NODE_MEM_USAGE[$node]}%)"
done
echo ""
read -p "❓ 위 노드들을 스케일 인 하시겠습니까? (y/n): " CONFIRM

if [[ "$CONFIRM" != "y" && "$CONFIRM" != "Y" ]]; then
  echo "🚫 스케일 인 취소됨"
  exit 0
fi

# 실행
for node in "${SCALE_IN_CANDIDATES[@]}"; do
  echo "🔥 스케일 인 대상: $node"

  kubectl drain "$node" --ignore-daemonsets --delete-emptydir-data --force

  FQDN="${node}.ap-northeast-2.compute.internal"
  INSTANCE_ID=$(aws ec2 describe-instances \
    --filters "Name=private-dns-name,Values=$FQDN" \
    --query "Reservations[].Instances[].InstanceId" \
    --output text \
    --region "$REGION")

  if [ -z "$INSTANCE_ID" ]; then
    echo "❌ EC2 인스턴스 ID 조회 실패: $node"
    continue
  fi

  aws ec2 terminate-instances --instance-ids "$INSTANCE_ID" --region "$REGION"
  echo "🛑 EC2 인스턴스 종료 완료: $INSTANCE_ID"
done

