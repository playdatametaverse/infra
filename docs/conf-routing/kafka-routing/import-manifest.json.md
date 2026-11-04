# import-manifest.json

원본 추적 기록의 파일별 라우팅 문서다.

- 대응 소스: `srcs/ansible/import-manifest.json`
- [원본 파일](../../../srcs/ansible/import-manifest.json) · [전체 파일 지도](../kafka-files.md)

## 역할

가져온 파일의 원본 경로·커밋·날짜·SHA256을 기록한다.

## 입력·기본값

`source`, `source_commit`, `imported_on`, `files[]`가 있다. 각 파일 항목은 `path`와 `sha256`이며 path는 `srcs/ansible` 기준이다.

## 처리와 연결

역할 13개 파일과 requirements.txt를 합쳐 14개 파일을 기록한다. 새로 만든 실행 파일·인벤토리·문서는 원본 복사 목록에 포함하지 않는다.

## 확인할 조건

해시는 원본 그대로 가져왔는지 확인하는 근거다. 실제 서비스 정상 동작을 보장하지 않는다. 향후 의도적으로 수정한 파일은 원본 해시와 달라질 수 있다.

이 문서는 파일 내용을 기준으로 작성했다. 실제 설치·운영 성공 여부는 [검증 기록](../kafka-validation.md)의 범위와 구분한다.

