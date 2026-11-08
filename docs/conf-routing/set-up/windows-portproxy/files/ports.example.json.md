# ports.example.json

소스: `srcs/set-up/windows-portproxy/ports.example.json`.

schemaVersion=1. services에 name/listenPort/connectPort, nodes에 id/listenAddress/distribution/services를 선언한다. 노드 1~6은 Windows .201~.206, Ubuntu-24.04를 가리킨다. 노드 1~3은 SSH·Kafka·Connect·PostgreSQL·Patroni·etcd·HAProxy 11개, 노드 4~6은 SSH 1개다.

초기 전달은 27→22, 9097→9092, 9098→9093, 8088→8083, 5437→5432, 8013→8008, 2384→2379, 2385→2380, 5005→5000, 5006→5001, 7005→7000이다. 예시는 자동으로 적용되지 않는다. 실제 배치에 없는 구성요소는 노드의 서비스 목록에서 제외한 운영 JSON을 지정한다.

WSL IP와 인증 정보는 넣지 않는다. 서비스/노드는 설정으로 확장하며 번호에 매번 +5를 수행하지 않는다. 다른 프로토콜은 지원하지 않는다. JSON 변경만으로 기존 수신 키를 삭제하지 않는다.
