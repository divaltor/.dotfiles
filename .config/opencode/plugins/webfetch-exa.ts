import { Plugin } from "@opencode/plugin"

const EXA_MCP_URL = "https://mcp.exa.ai/mcp"
const REQUEST_TIMEOUT_MS = 30_000

type McpResponse = {
  error?: {
    code?: number
    message?: string
  }
  result?: {
    isError?: boolean
    content?: Array<{
      type?: string
      text?: string
    }>
  }
}

type Arguments = {
  url: string
  maxCharacters?: number
}

// Mirrors Core's "Allow always" patterns; the plugin SDK does not export Permission.site.
function site(url: string) {
  const origin = /^https?:\/\/[^/\\?#@\s*]+(?=[/\\?#]|$)/i.exec(url)?.[0]
  if (origin) return [origin, `${origin}/*`]
  return /[*?]/.test(url) ? [] : [url]
}

function parsePayload(payload: string): string | undefined {
  const trimmed = payload.trim()
  if (!trimmed.startsWith("{")) return

  const response = JSON.parse(trimmed) as McpResponse
  if (response.error) {
    throw new Error(response.error.message ?? `Exa MCP error ${response.error.code ?? "unknown"}`)
  }

  const output = response.result?.content
    ?.filter((item) => item.type === "text" && item.text)
    .map((item) => item.text)
    .join("\n\n")

  if (response.result?.isError) throw new Error(output || "Exa MCP web fetch failed")
  return output || undefined
}

function parseResponse(body: string): string {
  const direct = parsePayload(body)
  if (direct) return direct

  for (const line of body.split("\n")) {
    if (!line.startsWith("data:")) continue
    const output = parsePayload(line.slice(5))
    if (output) return output
  }

  throw new Error("Exa MCP returned no webpage content")
}

export default Plugin.define({
  id: "divaltor.webfetch-exa",
  setup: async (ctx) => {
    await ctx.tool.transform((tools) => {
      tools.add({
        name: "webfetch",
        options: { codemode: { pinned: true, idempotent: true }, permission: "webfetch" },
        description:
          "Read a webpage as clean markdown. Use after websearch when search highlights are insufficient or when full content is needed.",
        input: {
          type: "object",
          properties: {
            url: {
              type: "string",
              format: "uri",
              description: "URL to read",
            },
            maxCharacters: {
              type: "integer",
              minimum: 1,
              description: "Maximum characters to extract per page (default: 3000)",
            },
          },
          required: ["url"],
          additionalProperties: false,
        },
        output: {
          type: "object",
          properties: {
            url: { type: "string" },
            output: { type: "string" },
          },
          required: ["url", "output"],
          additionalProperties: false,
        },
        execute: async (raw, context) => {
          const input = raw as Arguments
          if (typeof input.url !== "string" || input.url.length === 0) {
            throw new Error("A URL is required")
          }

          await ctx.permission.assert({
            sessionID: context.sessionID,
            agent: context.agent,
            action: "webfetch",
            resources: [input.url],
            save: site(input.url),
            metadata: input,
          })

          const controller = new AbortController()
          const abort = () => controller.abort(context.signal.reason)
          if (context.signal.aborted) abort()
          else context.signal.addEventListener("abort", abort, { once: true })
          const timeout = setTimeout(
            () => controller.abort(new Error("Exa MCP web fetch timed out")),
            REQUEST_TIMEOUT_MS,
          )

          try {
            const apiKey = process.env.EXA_API_KEY
            const response = await fetch(EXA_MCP_URL, {
              method: "POST",
              headers: {
                Accept: "application/json, text/event-stream",
                "Content-Type": "application/json",
                ...(apiKey ? { "x-api-key": apiKey } : {}),
              },
              body: JSON.stringify({
                jsonrpc: "2.0",
                id: 1,
                method: "tools/call",
                params: {
                  name: "web_fetch_exa",
                  arguments: {
                    urls: [input.url],
                    maxCharacters: input.maxCharacters,
                  },
                },
              }),
              signal: controller.signal,
            })

            if (!response.ok) {
              throw new Error(`Exa MCP request failed: ${response.status} ${response.statusText}`)
            }

            const output = parseResponse(await response.text())
            return {
              output: { url: input.url, output },
              content: output,
              metadata: { url: input.url },
            }
          } finally {
            clearTimeout(timeout)
            context.signal.removeEventListener("abort", abort)
          }
        },
      })
    })
  },
})
