#!/bin/bash

while true
do
  echo "⏳ scale-out.sh 실행 시작: $(date)"
  bash ./scale-out.sh
  echo "✅ 실행 완료: $(date)"
  sleep 10
done