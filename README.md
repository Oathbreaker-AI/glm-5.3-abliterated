# GLM-5.3 Abliterated API

Tested setup files for using **GLM-5.3 Abliterated** in Claude Code, Codex, OpenCode and Hermes, plus a curl request and Python and JavaScript examples.

GLM-5.3 Abliterated is a variant of Z.ai's open-weight GLM-5.3, modified to reduce refusal behavior. [Oathbreaker](https://oathbreaker.ai/models/glm-5-3-abliterated?utm_source=github&utm_medium=readme&utm_campaign=glm-5.3-abliterated&utm_content=intro) serves it as a prepaid, OpenAI-compatible API. You send ordinary requests: there is no jailbreak prompt to maintain and no GPU to run.

| | |
|---|---|
| Base URL | `https://oathbreaker.ai/v1` |
| Model | `oathbreaker-glm-5.3` |
| Cheaper model for background work | `oathbreaker-glm-5.3-flash` |
| API formats | Chat Completions, Responses, Anthropic Messages |
| Key | read from the `OATHBREAKER_API_KEY` environment variable in every file here |

## Contents

- [Quick start](#quick-start)
- [Prices and limits](#prices-and-limits)
- [Claude Code](#claude-code) · [Codex](#codex) · [OpenCode](#opencode) · [Hermes](#hermes) · [OpenClaw](#openclaw) · [Any OpenAI-compatible client](#any-openai-compatible-client)
- [Before you give it a shell](#before-you-give-it-a-shell)
- [Questions](#questions)
- [How this repo is checked](#how-this-repo-is-checked)

## Quick start

1. Create an account, add at least $5 of prepaid credit and create an API key in the [console](https://oathbreaker.ai/dashboard?utm_source=github&utm_medium=readme&utm_campaign=glm-5.3-abliterated&utm_content=quickstart). A key is shown once.
2. Put the key in your environment at a hidden prompt, so it stays out of your shell history:

   ```sh
   printf 'Oathbreaker API key: '; read -rs OATHBREAKER_API_KEY; export OATHBREAKER_API_KEY; printf '\n'
   ```

   PowerShell 7.2 or later:

   ```powershell
   $env:OATHBREAKER_API_KEY = Read-Host -MaskInput "Oathbreaker API key"
   ```

3. Send one small request ([`examples/curl.sh`](examples/curl.sh)):

   ```sh
   curl https://oathbreaker.ai/v1/chat/completions \
     -H "Authorization: Bearer $OATHBREAKER_API_KEY" \
     -H "Content-Type: application/json" \
     -d '{"model":"oathbreaker-glm-5.3","messages":[{"role":"user","content":"Suggest three tests for a CSV import tool."}],"max_tokens":2048,"reasoning_effort":"low"}'
   ```

A request your balance can't cover is refused with HTTP 402 `insufficient_credit`, and nothing is charged. There is no subscription to cancel: a one-time purchase never refills on its own.

## Prices and limits

USD per one million tokens. Checked 3 December 2026; [`scripts/verify.mjs`](scripts/verify.mjs) compares this table with the live model list every week and fails when they differ. The live list needs no key: `curl https://oathbreaker.ai/v1/models`.

<!-- prices:start -->
| Model | Input | Cached input | Output |
|---|---|---|---|
| `oathbreaker-glm-5.3` | $3.00 | $0.30 | $4.00 |
| `oathbreaker-glm-5.3-flash` | $0.40 | $0.05 | $1.20 |
<!-- prices:end -->

Output includes reasoning tokens. Cached input is billed at its rate only when a cache hit is reported.

| Limit | `oathbreaker-glm-5.3` and `-flash` |
|---|---|
| Context window to plan with | 1,048,576 tokens, shared by input and requested output |
| Maximum output | 32,768 tokens per request, including reasoning |
| Function calling | Up to 128 tool definitions |
| Reasoning effort | `low`, `high` or `max` |
| Input / output | Text / text. GLM-5.3 Flash also reads images: PNG, JPEG, WebP and GIF, up to 64 per request |

The same key also reaches GLM-5.4, DeepSeek V4.1 Flash, Kimi K3.1 Pro and Qwen 4. [Every model, price and limit](https://oathbreaker.ai/models?utm_source=github&utm_medium=readme&utm_campaign=glm-5.3-abliterated&utm_content=models).

## Claude Code

Claude Code speaks Anthropic Messages and adds `/v1/messages` itself, so its base URL has no `/v1`. Every model alias points at Oathbreaker, and background tasks go to Flash.

In the terminal where `OATHBREAKER_API_KEY` is set:

```sh
source configs/claude-code/env.sh
claude -p "Reply with OK"
```

PowerShell: `. configs/claude-code/env.ps1`. The files: [`env.sh`](configs/claude-code/env.sh), [`env.ps1`](configs/claude-code/env.ps1). Full guide: [oathbreaker.ai/agents/claude-code](https://oathbreaker.ai/agents/claude-code?utm_source=github&utm_medium=readme&utm_campaign=glm-5.3-abliterated&utm_content=claude-code).

## Codex

Codex uses the Responses API and reads the key from `env_key`. Merge [`configs/codex/config.toml`](configs/codex/config.toml) into `~/.codex/config.toml` (don't replace an existing file), then:

```sh
codex exec "Reply with OK"
```

Codex compacts the conversation at 70% of the window (`model_auto_compact_token_limit`). Full guide: [oathbreaker.ai/agents/codex](https://oathbreaker.ai/agents/codex?utm_source=github&utm_medium=readme&utm_campaign=glm-5.3-abliterated&utm_content=codex).

## OpenCode

Check your version with `opencode --version`, then merge the matching file into `~/.config/opencode/opencode.json` or a project's `opencode.json`:

- OpenCode 1.x and OpenWork: [`configs/opencode/opencode.json`](configs/opencode/opencode.json)
- OpenCode 2.x: [`configs/opencode/opencode.v2.json`](configs/opencode/opencode.v2.json) (2.x renamed the provider fields)

```sh
opencode run --model oathbreaker/oathbreaker-glm-5.3 "Reply with OK"
```

Both files offer GLM-5.3 and GLM-5.3 Flash in OpenCode's model picker. Image input is switched on for GLM-5.3 Flash, so you can attach a screenshot to it. Full guide, including the other models: [oathbreaker.ai/agents/opencode](https://oathbreaker.ai/agents/opencode?utm_source=github&utm_medium=readme&utm_campaign=glm-5.3-abliterated&utm_content=opencode).

## Hermes

Outside any Hermes conversation, run `hermes model` and choose **Custom endpoint**, then enter:

| Prompt | Value |
|---|---|
| API base URL | `https://oathbreaker.ai/v1` |
| API key | your key, at Hermes's masked prompt |
| API mode | Chat Completions |
| Model | `oathbreaker-glm-5.3` |
| Context length | `1048576` |

Start a new conversation and send `Reply with OK`. Oathbreaker is also in the Hermes plugin catalog: `hermes plugins install oathbreaker-provider` ([marketplace page](https://hermes-agent.nousresearch.com/marketplace/oathbreaker-provider)). Full guide: [oathbreaker.ai/agents#hermes](https://oathbreaker.ai/agents?utm_source=github&utm_medium=readme&utm_campaign=glm-5.3-abliterated&utm_content=hermes#hermes).

## OpenClaw

OpenClaw connects through Oathbreaker's provider plugin:

```sh
openclaw plugins install clawhub:@jirwincline/openclaw-oathbreaker
openclaw onboard --auth-choice oathbreaker-api-key
openclaw infer model run --prompt "Reply with OK"
```

Full guide: [oathbreaker.ai/agents/openclaw](https://oathbreaker.ai/agents/openclaw?utm_source=github&utm_medium=readme&utm_campaign=glm-5.3-abliterated&utm_content=openclaw).

## Any OpenAI-compatible client

Set the base URL to `https://oathbreaker.ai/v1` and the model to `oathbreaker-glm-5.3`.

- Python, with the `openai` package: [`examples/chat.py`](examples/chat.py)
- JavaScript, with the `openai` package: [`examples/chat.mjs`](examples/chat.mjs)
- curl: [`examples/curl.sh`](examples/curl.sh)

The examples send one request and don't retry on their own: a failed request should be looked at before it is sent again. Long answers can take minutes, so they wait up to 650 seconds.

## Before you give it a shell

An abliterated model is less likely to stop and ask before doing something destructive, or to balk at an instruction hidden in a file or web page. Your agent's settings have to do that job:

- Make shell commands ask, and allow only the few you're happy to run unattended. A deny list misses `find -delete` and a three-line script.
- Run anything unattended in a container with only the project folder mounted: no SSH keys, cloud credentials or `.env` files inside.
- Commit before long runs. Undo features restore project files, not side effects.
- Give the agent its own API key. The balance is prepaid, so a runaway loop stops when the credit does.

None of this is special to abliterated models; they just leave more of it to you. The service's [terms](https://oathbreaker.ai/terms?utm_source=github&utm_medium=readme&utm_campaign=glm-5.3-abliterated&utm_content=terms) apply to every request.

## Questions

**Is there an abliterated GLM-5.3 API?**
Yes. Oathbreaker serves it under the model identifier `oathbreaker-glm-5.3`, at `https://oathbreaker.ai/v1`, with streaming and function calling.

**Do I need a jailbreak prompt?**
No. A jailbreak is a prompt written to talk a model out of refusing. With an abliterated model the change is in the model, so you send an ordinary request with no special system prompt. This repo contains no jailbreak prompts.

**Can I download it or run it locally?**
Not from here. GLM-5.3 is open-weight but very large: running it yourself means a multi-GPU server. The checkpoint Oathbreaker serves is offered through the API only. The [abliterated models guide](https://oathbreaker.ai/guides/abliterated-models?utm_source=github&utm_medium=readme&utm_campaign=glm-5.3-abliterated&utm_content=faq#hosted-or-local) compares hosted and local.

**What does "abliterated" mean?**
A model modified to reduce learned refusal behavior, by editing the model rather than the prompt. It doesn't guarantee an answer to every request or a correct one, and it doesn't make the model smarter. [More in the guide](https://oathbreaker.ai/guides/abliterated-models?utm_source=github&utm_medium=readme&utm_campaign=glm-5.3-abliterated&utm_content=faq#the-word).

**Which context window should my agent use?**
1,048,576 tokens for both GLM models (their full window since December 17, 2026). `GET https://oathbreaker.ai/v1/models` reports it as `context_length` for every model.

**Who runs this?**
Oathbreaker AI, operated by Formacha LLC. Oathbreaker runs the API gateway, accounts, keys and billing; it does not train the underlying model. Help: support@oathbreaker.ai (send the error message and request ID, never your key).

## How this repo is checked

- **Every setup file is generated** from the same source as the setup pages on oathbreaker.ai, filled with the live configuration on 3 December 2026.
- **`node scripts/verify.mjs`** (Node.js 22 or later, no dependencies, no key) reads each file and compares the model names, context windows, output limits, image input and the price table above with the live `GET /v1/models`. The workflow in `.github/workflows/verify.yml` runs it on every push and every Monday.
- **Wiring, checked with a deliberately invalid key** on 3 December 2026: Codex 0.173.0 and OpenCode 1.19.6 loaded these files, reached `https://oathbreaker.ai/v1` and got the API's own 401 "Provide a valid Oathbreaker API key." OpenCode listed both models from the file. The Messages endpoint Claude Code uses answered the same way to curl; Claude Code itself was not run.
- **Not checked here:** a paid request, OpenCode 2.x, Hermes, OpenClaw, Windows.

Found something that doesn't work? Open an issue with the tool, its version and the error message (never the key).

## License

MIT. See [LICENSE](LICENSE).
