# roles/patroni/templates/patroni.yml.j2

Patroni 설정 템플릿의 파일별 라우팅 문서다.

- 대응 소스: `srcs/ansible/roles/patroni/templates/patroni.yml.j2`
- [소스 파일](../../../../../../../../srcs/ansible/roles/patroni/templates/patroni.yml.j2) · [묶음 README](../../../../README.md)

## 역할

prepare가 만든 설정 객체를 YAML로 직렬화한다.

## 입력·기본값

patroni_configuration.

## 처리와 연결

to_nice_yaml(indent=2)로 REST·etcd·bootstrap·PostgreSQL 설정을 출력한다.

## 확인할 조건

DB 비밀번호를 포함하므로 configure가0600으로 배치하고 no_log로 다룬다. 템플릿만으로 운영 DCS 변경이 적용되지는 않는다.
