import { test } from "node:test";
import assert from "node:assert/strict";

process.env.TELEGRAM_BOT_TOKEN = "test-bot-token";
process.env.TELEGRAM_WEBHOOK_SECRET = "test-webhook-secret";
process.env.TELEGRAM_ALLOWED_CHATS = "123";
process.env.TELEGRAM_WORKSPACE_ID = "ws_test";

const calls: Array<{ url: string; body: Record<string, unknown> | null }> = [];
const originalFetch = globalThis.fetch;
globalThis.fetch = (async (input: Parameters<typeof fetch>[0], init?: RequestInit) => {
  calls.push({
    url: String(input),
    body: typeof init?.body === "string" ? (JSON.parse(init.body) as Record<string, unknown>) : null,
  });
  return new Response(JSON.stringify({ ok: true }), { status: 200, headers: { "content-type": "application/json" } });
}) as typeof fetch;

const { buildDeskApp } = await import("../deskApp.js");

test("telegram webhook validates its secret and answers commands from allowlisted chats", async () => {
  const app = await buildDeskApp();
  try {
    const unauthorized = await app.inject({
      method: "POST",
      url: "/v1/telegram/webhook",
      headers: { "x-telegram-bot-api-secret-token": "wrong" },
      payload: { message: { chat: { id: 123 }, text: "/help" } },
    });
    assert.equal(unauthorized.statusCode, 401);

    const help = await app.inject({
      method: "POST",
      url: "/v1/telegram/webhook",
      headers: { "x-telegram-bot-api-secret-token": "test-webhook-secret" },
      payload: { message: { chat: { id: 123 }, text: "/help" } },
    });
    assert.equal(help.statusCode, 200);
    assert.equal(calls.length, 1);
    assert.match(calls[0]!.url, /api\.telegram\.org\/bottest-bot-token\/sendMessage/);
    assert.equal(calls[0]!.body?.chat_id, "123");
    assert.match(String(calls[0]!.body?.text), /MEDYSPACE Desk commands/);

    const denied = await app.inject({
      method: "POST",
      url: "/v1/telegram/webhook",
      headers: { "x-telegram-bot-api-secret-token": "test-webhook-secret" },
      payload: { message: { chat: { id: 999 }, text: "/help" } },
    });
    assert.equal(denied.statusCode, 200);
    assert.equal(calls.length, 2);
    assert.equal(calls[1]!.body?.chat_id, "999");
    assert.match(String(calls[1]!.body?.text), /not on the Desk allowlist/);
  } finally {
    await app.close();
    globalThis.fetch = originalFetch;
  }
});
