import type { EngineInterface, Register } from 'claude-code'

// Same threshold as ~/.claude/statusline.sh (CLEAR_HINT_TOKENS).
const CLEAR_HINT_TOKENS = 120_000

async function refresh($: EngineInterface, model: string | undefined, effort: string | undefined) {
  const { context, cost } = await $.session.usage()
  const tokens = context.tokens ?? 0
  const parts = [
    [model ?? (await $.session.model()), effort].filter(Boolean).join(' '),
    `ctx ${Math.floor(tokens / 1000)}k (${Math.floor(context.percent ?? 0)}%)`,
    `$${(Math.floor((cost?.usd ?? 0) * 100) / 100).toFixed(2)}`,
  ]
  if (tokens >= CLEAR_HINT_TOKENS) parts.push('new task? /clear')
  $.ui.status(parts.join(' | '))
}

export const register: Register = on => {
  // turn.step is the only event that carries the effort; keep the latest seen.
  let model: string | undefined
  let effort: string | undefined

  on('session.start', async ($, e, next) => {
    const result = await next(e)
    await refresh($, model, effort)
    return result
  })

  on('turn.step', async function* ($, e, next) {
    model = e.model
    effort = typeof e.effort === 'number' ? `effort ${e.effort}` : e.effort
    return yield* next(e)
  })

  on('turn.complete', async ($, e, next) => {
    const result = await next(e)
    await refresh($, model, effort)
    return result
  })
}
