# aws/inventory/secrets.example.yml

AWS 비밀번호 입력 예제의 파일별 라우팅 문서다.

- 대응 소스: `srcs/ansible/aws/inventory/secrets.example.yml`
- [소스 파일](../../../../../../../srcs/ansible/aws/inventory/secrets.example.yml) · [묶음 README](../../../README.md)

## 역할

AWS DB 관리자·복제 비밀번호의 변수 이름을 제공한다.

## 입력·기본값

vault_postgresql_superuser_password와 vault_postgresql_replication_password 기본 null.

## 처리와 연결

실제 값은 secrets.local.yml에서 extra-vars로 전달한다.

## 확인할 조건

홈서버 비밀번호를 자동 재사용하지 않는다. 실제 비밀값 파일은 추적에서 제외하며 필요하면 Vault로 암호화한다.
