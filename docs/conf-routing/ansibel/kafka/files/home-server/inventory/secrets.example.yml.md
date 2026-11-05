# home-server/inventory/secrets.example.yml

홈서버 비밀번호 입력 예제의 파일별 라우팅 문서다.

- 대응 소스: `srcs/ansible/home-server/inventory/secrets.example.yml`
- [소스 파일](../../../../../../../srcs/ansible/home-server/inventory/secrets.example.yml) · [묶음 README](../../../README.md)

## 역할

필요한 비밀 변수 이름만 제공한다.

## 입력·기본값

vault_postgresql_superuser_password, vault_postgresql_replication_password 기본 null.

## 처리와 연결

실제 값은 추적 제외된 secrets.local.yml에 넣고 extra-vars로 전달한다. 필요하면 Vault로 암호화한다.

## 확인할 조건

예제 자체에 운영 비밀번호를 저장하지 않는다. null·빈 값·두 계정의 같은 비밀번호는 입력 검사에서 거부한다.
