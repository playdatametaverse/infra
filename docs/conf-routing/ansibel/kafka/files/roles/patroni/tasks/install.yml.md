# roles/patroni/tasks/install.yml

Patroni 전용 Python 런타임 설치의 파일별 문서다.

- 대응 소스: `srcs/ansible/roles/patroni/tasks/install.yml`
- [소스 파일](../../../../../../../../srcs/ansible/roles/patroni/tasks/install.yml) · [묶음 README](../../../../README.md) · [파일 지도](../../../../../../../ansinle/kafka-files.md)

## 역할

시스템 Python을 변경하지 않고 Miniforge와 mamba로 Patroni 실행 환경을 만든다. 기본 경로는 `/opt/patroni-miniforge`, `/opt/patroni-runtime`이며 `/mnt`는 사용하지 않는다. DB 초기화·서비스 기동은 다른 작업의 책임이다.

## 입력·기본값

`inspect.yml`이 설정한 `patroni_had_database`가 필요하다. 기본 버전은 Miniforge 26.9.4-0, Python 3.13.18, Patroni 4.1.5다. `patroni_miniforge_dir`, `patroni_env_dir`, 버전·설치 파일 해시를 defaults에서 받는다. 경로는 서로 겹치지 않는 전용 절대경로로 변경할 수 있다.

`patroni_runtime_inspect_only: true`이면 읽기 검사만 실행한다. 전체 실행에서는 false 또는 미설정으로 사용한다.

## 처리와 연결

경로·관리 기록 확인 → 기존 Python·고정 패키지 버전·etcd3/psycopg2 드라이버·pip check 확인 → 설치 필요 여부 판정 → 새 노드에 Miniforge 설치 → conda-forge Python 환경 생성 → 전달된 requirements 설치 → 실제 버전·의존성 재검증 → 완료 기록 저장 순서다.

Miniforge 설치 파일은 [공식 릴리스](https://github.com/conda-forge/miniforge/releases/tag/26.9.4-0)의 Linux x86_64 파일을 고정 SHA256으로 확인한다. [공식 Miniforge 안내](https://conda-forge.org/miniforge/)에 있는 배포 파일을 사용하며 셸 초기화나 시스템 Python 교체를 하지 않는다.

`<patroni_env_dir>.ansible.json`은 경로·버전·설치 파일 해시·requirements SHA256과 installing/ready 상태를 기록한다. `<patroni_env_dir>/requirements.txt`는 원자료 내용을 LF 줄바꿈으로 읽어 복사하며, 해시도 같은 텍스트로 계산한다. 이 기록과 실제 환경이 모두 맞으면 재실행에서 다운로드·mamba·pip 설치를 생략한다.

## 확인할 조건

관리 기록 없는 기존 환경, 경로 링크, 기록과 다른 버전·경로는 덮어쓰지 않는다. 새 DB 노드에서 installing 기록이 남은 설치만 재개한다. 기존 DB가 있거나 ready 기록이 있는데 실제 Python·패키지·의존성·해시가 다르면 자동 수리나 업그레이드 없이 중단한다. 운영 런타임 교체는 별도 유지보수 절차가 필요하다.

최초 설치에는 GitHub·conda-forge·Python 패키지 저장소 접근과 관리자 권한이 필요하다. conda의 Python과 pip 패키지는 지정 버전을 검증하지만 conda의 전이 라이브러리 전체를 고정한 lock 파일은 아니다.
