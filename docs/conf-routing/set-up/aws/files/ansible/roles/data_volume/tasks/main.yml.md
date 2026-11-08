# ansible/roles/data_volume/tasks/main.yml

- 대응 소스: `srcs/set-up/aws/ansible/roles/data_volume/tasks/main.yml`
- [소스 파일](../../../../../../../../../srcs/set-up/aws/ansible/roles/data_volume/tasks/main.yml)

NVMe EBS ID·서명·기존 관리 기록·마운트를 확인한다. 확인된 빈 디스크만 ext4 생성 후 UUID로 마운트한다. 미관리 기존 파일시스템은 거부한다.

이 파일의 정적 검증과 실제 배포 결과는 별개다. 실행 상태는 작업 폴더의 validation.md를 확인한다.
