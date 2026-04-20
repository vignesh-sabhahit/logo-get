# logo-get

> A Claude Code skill that fetches verified company logos in parallel, with visual verification by the host LLM.

`logo-get` takes a comma-separated list of company names, dispatches parallel sub-agents to search the open web, downloads candidate logo images, **visually verifies each one** (correct company, current variant, accurate brand colors, prefers full wordmark over icon-only), and saves the winners to disk.

```
/logo-get notion, linear, supabase
```

```
Saved to: /Users/you/project/logos/

notion    ✓  notion.svg     (Tier 1 website, SVG)
linear    ✓  linear.png     (Tier 1 website, 1024×256 PNG, wordmark)
supabase  ✓  supabase.svg   (Tier 1 website, SVG)
```

## Why this exists

Most logo-fetching tools either (a) require a paid API key (Clearbit, Brandfetch) or (b) return whatever Google Images puts on top — often the wrong company, fan art, or an outdated variant. `logo-get` uses the host LLM to *visually verify* each candidate before saving, with strict-by-default checks for identity, currency, brand-color accuracy, and wordmark preference.

No API keys. No accounts. No paid services.

## Install

### One-line installer

```bash
curl -sSL https://raw.githubusercontent.com/vignesh-sabhahit/logo-get/main/install.sh | bash
```

### Manual install

```bash
git clone https://github.com/vignesh-sabhahit/logo-get.git
mkdir -p ~/.claude/skills/logo-get
cp logo-get/SKILL.md ~/.claude/skills/logo-get/
```

Then in any Claude Code session:

```
/logo-get apple, google, microsoft
```

> ⭐ **If you find this useful, please star the repo.** It helps others discover it and keeps the project alive. There is no paywall, no signup, no telemetry — just a polite ask.

## Usage

```
/logo-get <company1>, <company2>, ... [--out <path>]
```

- **Comma-separated** company names (commas required, even when names have no spaces).
- **Optional `--out <path>`**: target directory. Defaults to `./logos/` in the current working directory.

### Examples

```
/logo-get apple, google, microsoft
/logo-get stripe, plaid, ramp --out ./brand-assets/
/logo-get jp morgan, coca cola, nvidia
```

## How it works

1. **Disambiguation** — the orchestrator scans the input list. For names with a clear dominant brand ("apple", "google"), it dispatches immediately. For ambiguous names ("acme", "delta"), it asks once upfront ("which Acme — Acme Corp, Acme Tools, Acme Markets?").
2. **Parallel fan-out** — one sub-agent per company, in waves of 8 max.
3. **Tiered search** per sub-agent:
   - **Tier 1**: the company's own website header / press kit / brand assets page
   - **Tier 2**: DuckDuckGo image search (no scrape blockers, returns parseable HTML)
   - **Tier 3**: Wikipedia infobox image
4. **Visual verification (strict)** — Claude `Read`s each downloaded image and checks: is this the right company? Is it the current logo? Are the brand colors correct? Is it the full wordmark (preferred) or icon-only? Failures fall through.
5. **Soft fallback** — if strict verification fails for any company, you get one batched prompt: "Show weaker matches for these?" You pick which to retry.
6. **Save** — verified logos saved as `<slug>.<ext>` (PNG / SVG / JPG / WebP — native format preserved, native aspect ratio preserved).

### Size requirements

- **Raster** (PNG, JPG, WebP): both dimensions ≥ 100 px, native aspect ratio preserved (no cropping or stretching).
- **SVG**: accepted regardless of viewBox size — vectors are infinitely scalable.

### Verification levels

| Check | Strict (default) | Soft (opt-in fallback) |
|---|---|---|
| Identity (right company) | required | required |
| Currency (current logo) | required | tolerated if recognizable |
| Brand colors | required | minor shifts tolerated |
| Variant | wordmark preferred; icon-only → soft fallback | icon-only OK |

## Port to other agentic CLIs

`SKILL.md` uses Claude Code-specific frontmatter (`name`, `description`, `argument-hint`, `user-invocable`) and assumes the `Skill`, `Agent`, `WebSearch`, `WebFetch`, `Read`, `Bash`, and `AskUserQuestion` tools. The **prompt body** is the portable artifact.

- **OpenAI Codex CLI**: paste the body into a custom slash command. The orchestration logic is model-agnostic; map "Agent tool" to whatever multi-process primitive Codex exposes.
- **OpenCode**: convert the frontmatter to OpenCode's command format; the multi-agent fan-out maps to their `agent` subcommand.
- **Aider / Cursor / generic chat**: use the prompt body as a system prompt for a one-off agent invocation. Drop the parallel fan-out — process sequentially instead.

The conceptual workflow (parallel sub-agents → tiered search → LLM visual verification → batched user prompt for soft fallback) ports cleanly. Tool names and parallelism mechanics need adapting per CLI.

## License

[MIT](./LICENSE)

## Keywords

claude code skill, claude code agent, logo fetcher, brand assets, company logo download, agent skill, claude skill, logo finder agent, fetch logo, download brand logo, brand color verification, multi-agent skill, parallel fan-out skill, agentic logo download, llm-verified logo, no-API logo fetch
