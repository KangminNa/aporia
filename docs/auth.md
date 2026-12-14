# 인증 구조

인증은 두 개로 나뉜다.

| | 누가 | 무엇을 |
|---|---|---|
| Claude 로그인 | Anthropic | Claude 사용자인지, 요금제가 커넥터를 허용하는지, 사용량이 남았는지 |
| Aporia 로그인 (OAuth) | 이 서버 | Aporia의 어느 사용자인지 |

- Aporia는 사용자의 **구독을 확인하지 않는다.** 확인할 방법도 없고 필요도 없다. 도구 호출이 들어왔다는 것 자체가 사용자가 구독 AI를 정상적으로 쓰고 있다는 뜻이다.
- 사용자의 Claude 비밀번호·세션 토큰은 **절대 받지 않는다.**

## 흐름
1. 사용자가 claude.ai(웹)에서 커스텀 커넥터로 `https://<도메인>/mcp`를 추가한다.
2. Claude가 `/.well-known/oauth-protected-resource/mcp` → `/.well-known/oauth-authorization-server`를 읽고 `/register`로 자기를 등록한다.
3. Claude가 사용자를 `/authorize`로 보낸다. `server/src/auth.ts`의 로그인 화면에서 Aporia 계정으로 로그인하면 `completeAuthorization`이 `{ userId, email }`을 토큰에 묶는다.
4. 이후 `/mcp` 요청마다 토큰이 오고, `ctx.props.userId`로 모든 쿼리 범위를 좁힌다.
5. 첫 호출 때 `ai_connections`에 행이 생기고, 앱의 "AI 연결" 화면이 실시간으로 "연결됨"이 된다.

## 할 일
- [ ] 로그인을 Sign in with Apple로 (앱과 같은 계정)
- [ ] 연결 해제: 앱에서 grant 취소 (`OAUTH_PROVIDER.revokeGrant`)
