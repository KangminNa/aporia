# Aporia

> 정답을 외우는 대신, 모르는 지점에서 함께 멈춰 생각하는 iPad 공부 앱.

사용자와 AI가 **같이 목차를 세우고 → 자료를 모으고 → 필기에 피드백하며 공부하고 → 막히면 모은 자료를 근거로 보충 설명을 끼워 넣어** "내 교재"를 쌓는다.

AI는 **사용자 본인의 Claude 구독**으로 돈다. Aporia는 LLM을 운영하지 않고, 사용자의 Claude에 **MCP 커넥터**로 붙어 도구와 데이터만 내준다.

## 구조

```
[iPad Claude 앱] ──대화──▶ [Anthropic의 Claude]  (LLM, 사용자 구독)
                                │ MCP 도구 호출 + OAuth 토큰
                                ▼
                     [server/ MCP 서버, Cloudflare Workers]  (LLM 없음)
                                │ user_id로 범위 제한
                                ▼
                     [supabase/ Postgres + Storage + Realtime]
                                ▲ 사용자 토큰 + RLS
                     [ios/ Aporia iPad 앱]  (필기, 자료함, 내 교재)
```

| 폴더 | 내용 | 상태 |
|---|---|---|
| `server/` | MCP 서버 + OAuth(로그인·연결 허용) | 타입 검사·로컬 OAuth 흐름 확인 |
| `supabase/` | 스키마, RLS, 실시간, 스냅샷 저장소 | 미적용 (Supabase 프로젝트 필요) |
| `ios/AporiaKit` | 모델·내 교재 트리 (Swift 패키지) | `swift test` 통과 |
| `ios/Aporia` | SwiftUI iPad 앱 (샘플 데이터로 동작) | Xcode 빌드 미확인 |
| `docs/` | 인증 구조, MCP 도구, 0단계 검증 목록 | |

## 시작하기

### 서버
```bash
cd server
npm install
cp .dev.vars.example .dev.vars   # Supabase 키 입력
npx wrangler kv namespace create OAUTH_KV   # 나온 id를 wrangler.jsonc에
npm run dev                       # http://localhost:8787/mcp
```
`PUBLIC_BASE_URL`은 서버가 실제로 열린 주소와 같아야 한다 (OAuth resource 검증).

### DB
Supabase 프로젝트를 만들고 `supabase/migrations/0001_init.sql`을 적용한다.

### iPad 앱
```bash
brew install xcodegen
cd ios && xcodegen && open Aporia.xcodeproj
```

## 문서
- [docs/auth.md](docs/auth.md): 사용자의 구독을 어떻게 쓰나 (구독은 확인하지 않는다)
- [docs/mcp-tools.md](docs/mcp-tools.md): AI가 쓰는 도구 목록
- [docs/phase0.md](docs/phase0.md): 개발 전에 직접 확인할 것

## 라이선스
[MIT](LICENSE)
