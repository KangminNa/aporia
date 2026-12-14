import type { McpServer } from "@modelcontextprotocol/sdk/server/mcp.js";
import { z } from "zod";
import { fail, ok, type ToolContext } from "./context";

/** ② 같이 모으기: 수집함(공유 시트·확장·스크린샷)으로 들어온 자료를 목차에 붙인다. */
export function registerCollectTools(server: McpServer, { db, userId }: ToolContext) {
  server.registerTool(
    "list_inbox",
    {
      description: "아직 목차에 붙지 않은 수집 자료를 가져온다. 각 자료가 어느 목차 항목에 맞는지, 지금 수준에 맞는지 제안할 것.",
      inputSchema: { limit: z.number().int().min(1).max(50).default(20) },
      annotations: { readOnlyHint: true },
    },
    async ({ limit }) => {
      const { data, error } = await db
        .from("resources")
        .select("id, kind, title, url, excerpt, video_timestamp_sec, note, created_at, source")
        .eq("user_id", userId)
        .eq("status", "inbox")
        .order("created_at", { ascending: false })
        .limit(limit);
      return error ? fail(error.message) : ok(data);
    },
  );

  server.registerTool(
    "add_resource",
    {
      description: "AI가 찾은 자료를 추가한다. 수집함에 'AI 제안'으로 들어가고 사용자가 앱에서 확인한다.",
      inputSchema: {
        kind: z.enum(["web", "video", "pdf", "note"]),
        title: z.string(),
        url: z.string().url().optional(),
        why: z.string().describe("왜 이 자료를 추천하는지, 어느 목차 항목에 쓰는지"),
        level: z.enum(["intro", "core", "advanced"]).optional(),
      },
    },
    async ({ kind, title, url, why, level }) => {
      const { data, error } = await db
        .from("resources")
        .insert({ user_id: userId, kind, title, url, note: why, level, status: "inbox", source: "ai" })
        .select("id")
        .single();
      return error ? fail(error.message) : ok(data);
    },
  );

  server.registerTool(
    "file_resource",
    {
      description: "자료를 목차 항목에 붙이거나, '나중에'로 미룬다.",
      inputSchema: {
        resource_id: z.string().uuid(),
        outline_item_id: z.string().uuid().optional(),
        status: z.enum(["filed", "later", "archived"]),
        level: z.enum(["intro", "core", "advanced"]).optional(),
      },
    },
    async ({ resource_id, outline_item_id, status, level }) => {
      if (status === "filed" && !outline_item_id) return fail("filed에는 outline_item_id가 필요해요.");
      const { error } = await db
        .from("resources")
        .update({ status, outline_item_id: outline_item_id ?? null, ...(level ? { level } : {}) })
        .eq("id", resource_id)
        .eq("user_id", userId);
      return error ? fail(error.message) : ok({ filed: resource_id });
    },
  );
}
