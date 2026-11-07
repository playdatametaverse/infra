#!/bin/bash

THRESHOLD=80
MAX_SCALE_OUT=5
REGION="ap-northeast-2"
SLACK_WEBHOOK_URL="https://hooks.slack.com/services/XXXX/XXXX/XXXX"  # 실제 Webhook URL로 교체하세요

NODES=($(kubectl get nodes --no-headers | awk '{print $1}'))

EXCEEDED_COUNT=0
SLACK_MESSAGE="*📈 스케일 아웃 체크 결과 (THRESHOLD ${THRESHOLD}%)*\n"

for node in "${NODES[@]}"; do
  usage=$(kubectl top node "$node" --no-headers)
  cpu_usage=$(echo "$usage" | awk '{gsub("%", "", $3); print $3}')
  mem_usage=$(echo "$usage" | awk '{gsub("%", "", $5); print $5}')

  echo "[$node] CPU=${cpu_usage}%, MEM=${mem_usage}%"
  SLACK_MESSAGE+="• \`$node\`: CPU=${cpu_usage}%, MEM=${mem_usage}%\n"

  if [ "$cpu_usage" -ge "$THRESHOLD" ] || [ "$mem_usage" -ge "$THRESHOLD" ]; then
    ((EXCEEDED_COUNT++))
  fi
done

if (( EXCEEDED_COUNT > 0 )); then
  SCALE_OUT_COUNT=$EXCEEDED_COUNT
  if (( SCALE_OUT_COUNT > MAX_SCALE_OUT )); then
    SCALE_OUT_COUNT=$MAX_SCALE_OUT
  fi

  echo "✅ [SCALE-OUT] $EXCEEDED_COUNT개 노드가 기준 초과 → EC2 $SCALE_OUT_COUNT개 생성"

  curl -X POST -H 'Content-type: application/json' --data "{
    \"text\": \"${SLACK_MESSAGE}\n➡️ 총 ${EXCEEDED_COUNT}개 노드가 ${THRESHOLD}% 이상 사용 중입니다.\n🚀 EC2 인스턴스 *${SCALE_OUT_COUNT}개*를 추가 생성합니다.\"
  }" "$SLACK_WEBHOOK_URL"

  # EC2 인스턴스 생성
  aws ec2 run-instances \
    --launch-template LaunchTemplateName=newords-workernode \
    --count "$SCALE_OUT_COUNT" \
    --region "$REGION"

  # 새 노드 조인 대기
  EXPECTED_NEW_NODES=$SCALE_OUT_COUNT
  WAIT_TIMEOUT=300         # 최대 5분 대기
  WAIT_INTERVAL=10         # 10초 간격으로 확인
  WAITED=0

  echo "⏳ 새 노드가 클러스터에 조인될 때까지 대기 중..."
  INITIAL_NODE_COUNT=$(kubectl get nodes --no-headers | wc -l)

  while true; do
    CURRENT_NODE_COUNT=$(kubectl get nodes --no-headers | wc -l)
    JOINED_NODES=$((CURRENT_NODE_COUNT - INITIAL_NODE_COUNT))

    if (( JOINED_NODES >= EXPECTED_NEW_NODES )); then
      echo "✅ 새 노드 $JOINED_NODES개 조인 완료"
      curl -X POST -H 'Content-type: application/json' --data "{
        \"text\": \"🧩 EC2 노드가 정상 조인되었습니다. (${JOINED_NODES}/${EXPECTED_NEW_NODES}개)\n⏱️ 총 대기 시간: ${WAITED}초\"
      }" "$SLACK_WEBHOOK_URL"
      break
    fi

    if (( WAITED >= WAIT_TIMEOUT )); then
      echo "⚠️ 타임아웃: $EXPECTED_NEW_NODES개 노드 중 $JOINED_NODES개만 조인됨"
      curl -X POST -H 'Content-type: application/json' --data "{
        \"text\": \"⚠️ 노드 조인 타임아웃: ${JOINED_NODES}/${EXPECTED_NEW_NODES}개만 조인되었습니다.\n⏱️ 대기 시간: ${WAITED}초\"
      }" "$SLACK_WEBHOOK_URL"
      break
    fi

    echo "⌛ 대기 중... 현재 조인 수: $JOINED_NODES / $EXPECTED_NEW_NODES"
    sleep "$WAIT_INTERVAL"
    WAITED=$((WAITED + WAIT_INTERVAL))
  done

else
  echo "✅ [정상] 스케일 아웃 조건 미충족"

  curl -X POST -H 'Content-type: application/json' --data "{
    \"text\": \"${SLACK_MESSAGE}\n❎ 스케일 아웃 조건을 만족하지 않아 인스턴스를 추가하지 않습니다.\"
  }" "$SLACK_WEBHOOK_URL"
fi
