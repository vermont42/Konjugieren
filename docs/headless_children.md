# What a headless child costs

A bare slash command, such as `claude -p "/usage"`, uses no tokens: the CLI answers it without sending
a request. A `claude -p` child given a real prompt pays full startup, which matters because the
authoring and mining pipelines spawn dozens of them. Measured on 2026-07-26 on CLI 2.1.220, with
`Reply with exactly the word OK. Use no tools.` on `claude-opus-5[1m]`:

| Config | cache_write (novel prefix) | total input | cost |
|---|---|---|---|
| This repo (40.9 KB `CLAUDE.md`, cupertino MCP, project skills) | 24,254 | 39,544 | $0.2503 |
| Empty dir (only the 1.6 KB global `CLAUDE.md`) | 6,471 | 21,746 | $0.0730 |
| Empty dir plus `--safe-mode` | 2,705 | 20,152 | $0.0365 |

The ~15–17k of `cache_read` common to all three is the fixed harness system prompt and core tool
schemas, already warm; `cache_write` is the part each configuration adds.

Project context therefore adds about **17,800 tokens** and nearly doubles a child's startup, but it
does not dominate: the irreducible harness base is still the larger half. Launching from an empty
directory is roughly a 45% cut, not a 95% one. `CLAUDE.md` is only ~10k of that 17,800; the rest is
the cupertino MCP server's ten tool schemas, the skill roster, and the agent definitions, all of
which travel with the working directory too.

If a child genuinely needs none of that, `--safe-mode` drops `CLAUDE.md`, skills, plugins, hooks,
and MCP while leaving OAuth authentication intact. Do **not** reach for `--bare`, which looks
similar but forces `ANTHROPIC_API_KEY` authentication and would bill at API rates.

To decide whether a wave of children fits in the five-hour window, run the `check-usage` skill.
