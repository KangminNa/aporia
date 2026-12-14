# MCP 도구

| 단계 | 도구 | 하는 일 |
|---|---|---|
| ① 같이 풀기 | `create_study_plan` | 공부 주제 만들기 |
| | `propose_outline` | 목차 초안 제안 (앱에서 수락해야 확정) |
| | `update_outline` | 항목 추가·이름·이동·완료 |
| | `get_study_map` | 주제와 목차, 진행·숙련도 |
| ② 같이 모으기 | `list_inbox` | 아직 분류 안 된 수집 자료 |
| | `add_resource` | AI가 찾은 자료를 수집함에 'AI 제안'으로 |
| | `file_resource` | 자료를 목차 항목에 붙이기 / 나중에 |
| ③ 공부·피드백 | `get_current_page` | 지금 필기 페이지 (인식 텍스트, 이미지 URL, 관련 자료) |
| | `add_feedback` | 페이지 위치에 힌트·질문·칭찬·실수 표시 |
| | `get_learner_profile` | 항목별 숙련도와 최근 실수 |
| | `set_mastery` | 숙련도 갱신 (근거 포함) |
| ④ 모르면 보충 | `add_explainer` | 모은 자료를 근거로 보충 설명을 목차 아래에 |

서버 `instructions`에 "정답보다 질문과 힌트", "보충은 모은 자료를 근거로 출처 표시", "오늘 공부 시작" 루틴이 들어 있다 (`server/src/server.ts`).

AI가 쓰기 쪽 도구로 바꾸는 것은 모두 앱 화면에 바로 보이고, 목차는 사용자가 수락해야 확정된다.
