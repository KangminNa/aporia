import type { SupabaseClient } from "@supabase/supabase-js";

export interface ToolContext {
  db: SupabaseClient;
  /** OAuth 토큰에서 온 사용자. 모든 쿼리는 이 값으로 범위를 좁힌다. */
  userId: string;
}

export function ok(data: unknown) {
  return { content: [{ type: "text" as const, text: JSON.stringify(data, null, 2) }] };
}

export function fail(message: string) {
  return { isError: true, content: [{ type: "text" as const, text: message }] };
}
