import type { OAuthHelpers } from "@cloudflare/workers-oauth-provider";

export interface Env {
  OAUTH_KV: KVNamespace;
  OAUTH_PROVIDER: OAuthHelpers;
  SUPABASE_URL: string;
  SUPABASE_ANON_KEY: string;
  SUPABASE_SERVICE_ROLE_KEY: string;
  PUBLIC_BASE_URL: string;
}

/** OAuth 승인 때 토큰에 묶어 두는 값. MCP 요청마다 ctx.props로 돌아온다. */
export interface Props {
  userId: string;
  email: string;
}
