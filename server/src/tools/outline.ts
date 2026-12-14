import type { McpServer } from "@modelcontextprotocol/sdk/server/mcp.js";
import { z } from "zod";
import { fail, ok, type ToolContext } from "./context";

const OutlineNode: z.ZodType<{ title: string; goal?: string; children?: unknown[] }> = z.lazy(() =>
  z.object({
    title: z.string(),
    goal: z.string().optional().describe("이 항목을 마치면 무엇을 할 수 있어야 하는지"),
    children: z.array(OutlineNode).optional(),
  }),
);

/** ① 같이 풀기: 공부 주제와 목차를 사용자와 함께 세운다. */
export function registerOutlineTools(server: McpServer, { db, userId }: ToolContext) {
  server.registerTool(
    "create_study_plan",
    {
      description: "새 공부 주제를 만든다. 목차는 propose_outline으로 따로 제안한다.",
      inputSchema: {
        title: z.string(),
        goal: z.string().describe("사용자가 말한 목표, 사용자의 말 그대로"),
        deadline: z.string().optional().describe("YYYY-MM-DD"),
      },
    },
    async ({ title, goal, deadline }) => {
      const { data, error } = await db
        .from("topics")
        .insert({ user_id: userId, title, goal, deadline })
        .select("id, title")
        .single();
      return error ? fail(error.message) : ok(data);
    },
  );

  server.registerTool(
    "propose_outline",
    {
      description:
        "주제의 목차 초안을 제안한다. 앱에 '제안됨' 상태로 표시되고, 사용자가 앱에서 수락·수정해야 확정된다. 확정 전에 사용자에게 무엇을 이미 아는지 먼저 물어볼 것.",
      inputSchema: {
        topic_id: z.string().uuid(),
        items: z.array(OutlineNode),
        rationale: z.string().describe("이 순서로 짠 이유, 사용자에게 보여줌"),
      },
    },
    async ({ topic_id, items, rationale }) => {
      const { data, error } = await db
        .from("outline_proposals")
        .insert({ user_id: userId, topic_id, items, rationale })
        .select("id")
        .single();
      return error ? fail(error.message) : ok({ proposal_id: data.id, status: "proposed" });
    },
  );

  server.registerTool(
    "update_outline",
    {
      description: "확정된 목차의 항목 하나를 추가·이름 변경·이동·완료 처리한다.",
      inputSchema: {
        topic_id: z.string().uuid(),
        op: z.enum(["add", "rename", "move", "set_status"]),
        item_id: z.string().uuid().optional(),
        parent_id: z.string().uuid().nullable().optional(),
        title: z.string().optional(),
        position: z.number().int().optional(),
        status: z.enum(["todo", "doing", "done"]).optional(),
      },
    },
    async (a) => {
      if (a.op === "add") {
        if (!a.title) return fail("add에는 title이 필요해요.");
        const { data, error } = await db
          .from("outline_items")
          .insert({ user_id: userId, topic_id: a.topic_id, parent_id: a.parent_id ?? null, title: a.title, position: a.position ?? 0 })
          .select("id")
          .single();
        return error ? fail(error.message) : ok(data);
      }
      if (!a.item_id) return fail("item_id가 필요해요.");
      const patch: Record<string, unknown> = {};
      if (a.op === "rename") patch.title = a.title;
      if (a.op === "move") Object.assign(patch, { parent_id: a.parent_id ?? null, position: a.position ?? 0 });
      if (a.op === "set_status") patch.status = a.status;
      const { error } = await db.from("outline_items").update(patch).eq("id", a.item_id).eq("user_id", userId);
      return error ? fail(error.message) : ok({ updated: a.item_id });
    },
  );

  server.registerTool(
    "get_study_map",
    {
      description: "사용자의 공부 주제와 목차(항목별 진행·숙련도 포함)를 가져온다.",
      inputSchema: { topic_id: z.string().uuid().optional() },
      annotations: { readOnlyHint: true },
    },
    async ({ topic_id }) => {
      let q = db
        .from("topics")
        .select("id, title, goal, deadline, outline_items(id, parent_id, title, status, position, mastery_level)")
        .eq("user_id", userId);
      if (topic_id) q = q.eq("id", topic_id);
      const { data, error } = await q;
      return error ? fail(error.message) : ok(data);
    },
  );
}
