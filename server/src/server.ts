import { McpServer } from "@modelcontextprotocol/sdk/server/mcp.js";
import { adminClient } from "./db";
import type { Env, Props } from "./env";
import { registerCollectTools } from "./tools/collect";
import { registerOutlineTools } from "./tools/outline";
import { registerStudyTools } from "./tools/study";

const INSTRUCTIONS = `Aporia는 사용자와 AI가 함께 목차를 세우고, 자료를 모으고, 필기에 피드백하며 "내 교재"를 쌓는 iPad 공부 앱이다.
원칙: 정답을 바로 주기보다 질문과 힌트로 사용자가 스스로 풀게 한다. 보충 설명은 사용자가 모은 자료를 근거로 쓰고 출처를 밝힌다.
사용자가 "오늘 공부 시작"이라고 하면: get_learner_profile → list_inbox(새 자료 분류 제안) → get_current_page(이어서 할 곳) 순서로 확인하고 오늘 할 일을 3개 이내로 제안한다.`;

export function buildServer(env: Env, props: Props): McpServer {
  const server = new McpServer(
    { name: "aporia", version: "0.1.0" },
    { instructions: INSTRUCTIONS },
  );
  const ctx = { db: adminClient(env), userId: props.userId };
  registerOutlineTools(server, ctx);
  registerCollectTools(server, ctx);
  registerStudyTools(server, ctx);
  void markConnected(ctx);
  return server;
}

/** 앱의 "AI 연결" 화면이 '연결됨'으로 바뀌는 근거. 첫 호출과 마지막 호출 시각만 남긴다. */
async function markConnected({ db, userId }: { db: ReturnType<typeof adminClient>; userId: string }) {
  await db.from("ai_connections").upsert(
    { user_id: userId, last_call_at: new Date().toISOString() },
    { onConflict: "user_id" },
  );
}
