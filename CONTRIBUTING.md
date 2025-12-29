## 브랜치 전략 (Git Branch Strategy)

우리는 **Git Flow**를 기반으로 하며, **작업 날짜**를 명시하여 타임라인을 관리합니다.

* **`main`**: 배포 가능한 상태의 코드가 모이는 브랜치 (Direct Push 금지)
* **`develop`**: 개발 중인 기능들이 통합되는 브랜치
* **`feature/*`**: 새로운 기능 개발 브랜치
    * 네이밍 규칙: `feature/날짜-기능명` (날짜는 `YYMMDD` 형식)
    * 예시: `feature/251229-music-player`, `feature/251230-login-ui`
* **`fix/*`**: 버그 수정 브랜치
    * 네이밍 규칙: `fix/날짜-이슈설명`
    * 예시: `fix/251229-crash-on-launch`

---

## 💬 커밋 메시지 규칙 (Commit Message Convention)

| 태그 | 설명 | 예시 |
| :--- | :--- | :--- |
| `[Feat]` | 새로운 기능 추가 | `[Feat] 노래 재생 기능 구현` |
| `[Fix]` | 버그 수정 | `[Fix] 로그인 시 앱 튕김 현상 수정` |
| `[Design]`| UI 디자인 변경 (코드 로직 변경 없음) | `[Design] 메인 화면 버튼 색상 변경` |
| `[Refactor]`| 코드 리팩토링 (기능 변경 없음) | `[Refactor] PlayerViewModel 로직 분리` |
| `[Docs]` | 문서 수정 (README 등) | `[Docs] 컨벤션 가이드 업데이트` |
| `[Chore]` | 빌드 설정, 패키지 매니저 등 기타 작업 | `[Chore] Alamofire 라이브러리 추가` |

**작성 예시:**
```text
[Feat] MusicKit 권한 요청 로직 추가

(하위 항목은 선택)
- Info.plist에 미디어 라이브러리 접근 권한 설명 추가
- 앱 실행 시 권한 팝업 노출 로직 구현
