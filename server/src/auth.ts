import type { AuthRequest } from "@cloudflare/workers-oauth-provider";
import { anonClient } from "./db";
import type { Env } from "./env";

/**
 * Claude가 커넥터를 추가할 때 띄우는 Aporia 로그인·연결 허용 화면.
 * 여기서 확인하는 것은 "Aporia의 어느 사용자인가"뿐이다.
 * 사용자의 Claude/ChatGPT 구독은 확인하지 않는다(그건 AI 회사가 한다).
 *
 * TODO: Sign in with Apple(앱과 같은 계정 체계). 지금은 Supabase 이메일·비밀번호.
 */
export async function handleAuthorize(request: Request, env: Env): Promise<Response> {
  if (request.method === "GET") {
    const oauthReq = await env.OAUTH_PROVIDER.parseAuthRequest(request);
    const client = await env.OAUTH_PROVIDER.lookupClient(oauthReq.clientId);
    return html(loginPage(btoa(JSON.stringify(oauthReq)), client?.clientName ?? "AI 앱"));
  }

  const form = await request.formData();
  const oauthReq = JSON.parse(atob(String(form.get("state")))) as AuthRequest;
  const email = String(form.get("email") ?? "");
  const password = String(form.get("password") ?? "");

  const { data, error } = await anonClient(env).auth.signInWithPassword({ email, password });
  if (error || !data.user) {
    const client = await env.OAUTH_PROVIDER.lookupClient(oauthReq.clientId);
    return html(loginPage(String(form.get("state")), client?.clientName ?? "AI 앱", "이메일이나 비밀번호가 맞지 않아요."), 401);
  }

  const { redirectTo } = await env.OAUTH_PROVIDER.completeAuthorization({
    request: oauthReq,
    userId: data.user.id,
    metadata: { label: email },
    scope: oauthReq.scope,
    props: { userId: data.user.id, email },
  });
  return Response.redirect(redirectTo, 302);
}

function html(body: string, status = 200): Response {
  return new Response(body, { status, headers: { "content-type": "text/html; charset=utf-8" } });
}

function esc(s: string): string {
  return s.replace(/[&<>"']/g, (c) => `&#${c.charCodeAt(0)};`);
}

function loginPage(state: string, clientName: string, error?: string): string {
  return `<!doctype html><html lang="ko"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>Aporia 연결</title>
<style>body{font-family:system-ui,sans-serif;background:#F6F6F3;color:#1B1B1A;display:grid;place-items:center;min-height:100vh;margin:0}
form{background:#fff;border:1px solid #E4E4DF;border-radius:14px;padding:28px;width:min(360px,90vw);display:grid;gap:12px}
input,button{font:inherit;min-height:44px;border-radius:10px;padding:0 12px;border:1px solid #D6D6CF}
button{background:#2F5BEA;color:#fff;border:none;font-weight:600}.err{color:#B3401A;font-size:14px}</style>
<form method="post">
<h1 style="margin:0;font-size:20px">Aporia 연결</h1>
<p style="margin:0;font-size:14px;color:#55554F">${esc(clientName)}이(가) 공부 맵, 자료함, 필기 페이지를 읽고 피드백을 남길 수 있게 됩니다.</p>
${error ? `<p class="err">${esc(error)}</p>` : ""}
<input type="hidden" name="state" value="${esc(state)}">
<input name="email" type="email" placeholder="이메일" required autocomplete="email">
<input name="password" type="password" placeholder="비밀번호" required autocomplete="current-password">
<button type="submit">로그인하고 연결 허용</button>
</form></html>`;
}
