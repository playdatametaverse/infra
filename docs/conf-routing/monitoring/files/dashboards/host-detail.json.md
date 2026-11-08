# host-detail.json

소스: `srcs/monitoring/dashboards/host-detail.json`.

Grafana Import용 UID `metaverse-host-detail`. 199·200·204·205·206의 서버 전체 지표를 동일한 화면으로 표시한다. 기존 `home-N` node 라벨을 사용하며 상단 수집 상태·CPU·메모리·루트 디스크 카드와 하단 추이 차트 4개로 구성한다.

CPU는 샘플링 오차로 생기는 범위 이탈을 0~100으로 제한한다. CPU·네트워크는 1분 rate, 화면은 10초 갱신이다. 사용률 카드 임계값은 40/60이며 네트워크 전송량에 퍼센트 임계값을 적용하지 않는다. 디스크는 루트(`/`), 자원은 WSL/Linux 기준이다. 네트워크 합계에서는 lo·veth·docker·br 인터페이스를 제외한다. `up=0`일 때 사용률·트래픽을 0으로 대체하지 않고 결측으로 표시한다. 전체 현황으로 돌아가는 링크를 제공한다.
