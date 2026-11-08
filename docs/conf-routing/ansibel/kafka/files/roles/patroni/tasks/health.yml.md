# roles/patroni/tasks/health.yml

Patroni 상태 대기의 파일별 라우팅 문서다.

- 대응 소스: `srcs/ansible/roles/patroni/tasks/health.yml`
- [소스 파일](../../../../../../../../srcs/ansible/roles/patroni/tasks/health.yml) · [묶음 README](../../../../README.md)

## 역할

3멤버와 리더1개가 정상 상태가 될 때까지 조회한다.

## 입력·기본값

각 노드의 `patroni_local_api`, 자기 Patroni 이름과 기대하는 노드 이름, health_retries60/health_delay5 기본값.

## 처리와 연결

로컬 API의 /cluster에서 members3개·leader1개·running/streaming3개를 확인하고 현재 리더 API와 실제 멤버 이름을 준비한다. 리더 이름이 자기 `patroni_name`과 같으면 `patroni_leader_api`에 로컬 API를 넣고, 다른 노드가 리더이면 응답의 광고 api_url을 정리해 사용한다. 이 결과는 동적 설정 조회·변경과 최종 검증에서도 재사용한다.

## 확인할 조건

REST 상태 조회이며 SQL·WAL 데이터 대사와 동일하지 않다. 인벤토리와 실제 멤버 이름도 대조한다.
