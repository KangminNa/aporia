import type { McpServer } from "@modelcontextprotocol/sdk/server/mcp.js";
import { z } from "zod";
import { fail, ok, type ToolContext } from "./context";

const MASTERY = ["모름", "개념 이해", "풀 수 있음", "응용 가능"] as const;

/** ③ 공부·피드백, ④ 모르면 보충. */
export function registerStudyTools(server: McpServer, { db, userId }: ToolContext) {
  server.registerTool(
    "get_current_page",
    {
      description:
        "사용자가 iPad에서 지금 보고 있는 필기 페이지를 가져온다: 인식된 필기 텍스트, 페이지 이미지 URL, 연결된 목차 항목과 자료.",
      inputSchema: {},
      annotations: { readOnlyHint: true },
    },
    async () => {
      const { data, error } = await db
        .from("pages")
        .select("id, title, ocr_text, snapshot_path, updated_at, outline_item_id, outline_items(title, resources(id, title, url, excerpt))")
        .eq("user_id", userId)
        .order("updated_at", { ascending: false })
        .limit(1)
        .maybeSingle();
      if (error) return fail(error.message);
      if (!data) return fail("아직 필기 페이지가 없어요.");
      let image_url: string | undefined;
      if (data.snapshot_path) {
        const signed = await db.storage.from("page-snapshots").createSignedUrl(data.snapshot_path, 300);
        image_url = signed.data?.signedUrl;
      }
      return ok({ ...data, image_url });
    },
  );

  server.registerTool(
    "add_feedback",
    {
      description:
        "필기 페이지의 특정 위치에 피드백을 남긴다. 앱의 페이지 위에 표시된다. 정답 대신 '어디를 다시 보라'는 힌트나 질문을 우선한다.",
      inputSchema: {
        page_id: z.string().uuid(),
        kind: z.enum(["hint", "question", "praise", "mistake"]),
        body: z.string().max(400),
        anchor: z
          .object({ x: z.number().min(0).max(1), y: z.number().min(0).max(1) })
          .optional()
          .describe("페이지 기준 상대 좌표(0~1)"),
      },
    },
    async ({ page_id, kind, body, anchor }) => {
      const { data, error } = await db
        .from("feedback")
        .insert({ user_id: userId, page_id, kind, body, anchor })
        .select("id")
        .single();
      return error ? fail(error.message) : ok(data);
    },
  );

  server.registerTool(
    "get_learner_profile",
    {
      description: "목차 항목별 숙련도(0 모름 ~ 3 응용 가능)와 최근 피드백에서 드러난 약점을 가져온다. 설명 수준을 맞출 때 쓴다.",
      inputSchema: { topic_id: z.string().uuid().optional() },
      annotations: { readOnlyHint: true },
    },
    async ({ topic_id }) => {
      let q = db.from("outline_items").select("id, title, mastery_level, topic_id").eq("user_id", userId);
      if (topic_id) q = q.eq("topic_id", topic_id);
      const items = await q;
      if (items.error) return fail(items.error.message);
      const recent = await db
        .from("feedback")
        .select("kind, body, created_at")
        .eq("user_id", userId)
        .eq("kind", "mistake")
        .order("created_at", { ascending: false })
        .limit(10);
      return ok({
        scale: MASTERY,
        items: items.data,
        recent_mistakes: recent.data ?? [],
      });
    },
  );

  server.registerTool(
    "set_mastery",
    {
      description: "대화나 풀이를 근거로 목차 항목의 숙련도를 갱신한다. 근거를 함께 남긴다.",
      inputSchema: {
        outline_item_id: z.string().uuid(),
        level: z.number().int().min(0).max(3),
        evidence: z.string(),
      },
    },
    async ({ outline_item_id, level, evidence }) => {
      const { error } = await db
        .from("outline_items")
        .update({ mastery_level: level, mastery_evidence: evidence })
        .eq("id", outline_item_id)
        .eq("user_id", userId);
      return error ? fail(error.message) : ok({ outline_item_id, level: MASTERY[level] });
    },
  );

  server.registerTool(
    "add_explainer",
    {
      description:
        "막힌 부분에 대한 보충 설명을 목차 항목 아래에 끼워 넣는다('내 교재'에 쌓임). 반드시 사용자가 모은 자료를 근거로 쓰고 source_resource_ids에 밝힐 것.",
      inputSchema: {
        outline_item_id: z.string().uuid(),
        title: z.string(),
        body_markdown: z.string(),
        level: z.enum(["intro", "core", "advanced"]),
        source_resource_ids: z.array(z.string().uuid()).min(1),
        triggered_by_page_id: z.string().uuid().optional(),
      },
    },
    async (a) => {
      const { data, error } = await db
        .from("explainers")
        .insert({
          user_id: userId,
          outline_item_id: a.outline_item_id,
          title: a.title,
          body_md: a.body_markdown,
          level: a.level,
          source_resource_ids: a.source_resource_ids,
          triggered_by_page_id: a.triggered_by_page_id ?? null,
        })
        .select("id")
        .single();
      return error ? fail(error.message) : ok(data);
    },
  );
}
