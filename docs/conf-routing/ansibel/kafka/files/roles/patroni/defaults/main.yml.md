# roles/patroni/defaults/main.yml

Patroni 기본값의 파일별 라우팅 문서다.

- 대응 소스: `srcs/ansible/roles/patroni/defaults/main.yml`
- [소스 파일](../../../../../../../../srcs/ansible/roles/patroni/defaults/main.yml) · [묶음 README](../../../../README.md)

## 역할

자료의 버전과 변경 가능한 복제·접속·메모리·WAL 설정을 제공한다.

## 입력·기본값

Patroni4.1.5/Python3.13.18, Miniforge 고정 배포 해시, /opt/patroni-runtime, /etc/patroni, quorum·동기1·strict=false, TTL30/loop10/retry10.

## 처리와 연결

초기 bootstrap.dcs와 운영 DCS 비교에 사용할 patroni_dynamic_config를 만든다. DB 메모리는 shared_buffers128MB/work_mem4MB/maintenance64MB/max_connections100이다.

## 확인할 조건

실제 비밀번호·복제 CIDR은 기본값이 없다. WAL logical·슬롯 사용 준비와 실제 CDC 슬롯 생성은 다르다. strict=false는 동기 대상 부재 시 비동기 쓰기를 허용할 수 있다.

## 현재 홈서버 반영 (2026-11-08)

`patroni_dynamic_config_base`에 `patroni_dynamic_config_overrides`를 재귀 병합한다. `patroni_slotsync_enabled` 기본값은 false, 주기는 2초, 허용 슬롯·추가 HBA는 빈 목록이다. 홈서버만 명시적으로 활성화한다.
