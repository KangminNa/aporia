import OAuthProvider from "@cloudflare/workers-oauth-provider";
import { WebStandardStreamableHTTPServerTransport } from "@modelcontextprotocol/sdk/server/webStandardStreamableHttp.js";
import { handleAuthorize } from "./auth";
import type { Env, Props } from "./env";
import { buildServer } from "./server";

/** /mcp: 토큰 검증을 통과한 요청만 들어온다. ctx.props에 사용자 정보가 있다. */
const mcpHandler = {
  async fetch(request: Request, env: Env, ctx: ExecutionContext): Promise<Response> {
    const props = (ctx as unknown as { props: Props }).props;
    // 무상태 모드: 요청마다 서버를 새로 만든다. 상태는 모두 Supabase에 있다.
    const server = buildServer(env, props);
    const transport = new WebStandardStreamableHTTPServerTransport({ sessionIdGenerator: undefined });
    await server.connect(transport);
    return transport.handleRequest(request);
  },
};

/** 그 밖의 경로: 로그인 화면과 상태 확인. */
const defaultHandler = {
  async fetch(request: Request, env: Env): Promise<Response> {
    const url = new URL(request.url);
    if (url.pathname === "/authorize") return handleAuthorize(request, env);
    if (url.pathname === "/") return new Response("Aporia MCP server");
    return new Response("Not found", { status: 404 });
  },
};

// resource는 배포 주소에 따라 달라지므로 첫 요청 때 env로 만든다.
let provider: OAuthProvider<Env> | undefined;

export default {
  fetch(request: Request, env: Env, ctx: ExecutionContext): Promise<Response> {
    provider ??= new OAuthProvider<Env>({
      apiRoute: "/mcp",
      apiHandler: mcpHandler,
      defaultHandler,
      authorizeEndpoint: "/authorize",
      tokenEndpoint: "/token",
      clientRegistrationEndpoint: "/register",
      scopesSupported: ["study"],
      resourceMetadata: {
        resource: `${env.PUBLIC_BASE_URL}/mcp`,
        scopes_supported: ["study"],
        resource_name: "Aporia",
      },
    });
    return provider.fetch(request, env, ctx);
  },
} satisfies ExportedHandler<Env>;
