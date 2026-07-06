# Gemini Omni Flash API Skill

Install an agent skill and run the Gemini Omni Flash video family through EvoLink.

Gemini Omni Flash supports text-to-video, image-to-video, reference-to-video, and video-edit workflows through the EvoLink async video API. This repository packages the full variant map, complete polling examples, and an installable agent skill in one npm package.

<a id="menu"></a>

## Menu

- [Agent Skill](#agent-skill-first)
- [Installation](#installation)
- [Agent Auto-Install](#agent-auto-install)
- [Getting an API Key](#getting-an-api-key)
- [API Quick Start](#api-quick-start)
- [Full First-Run Flow](#full-first-run-flow)
- [API Reference](#api-reference)
- [Showcase](#showcase)
- [Troubleshooting](#troubleshooting)
- [Compatibility](#compatibility)
- [Community](#community)
- [License](#license)

## AI Agent?

Open [llms-install.md](./llms-install.md). It gives agents the exact install command, key handoff, non-generating key validation step, and ready-to-use prompts for every Gemini Omni Flash variant.

<a id="agent-skill-first"></a>

## Agent Skill

Primary agent install:

```bash
skills.sh add evolink-gemini-omni-flash@latest
```

Fallback direct install:

```bash
npx evolink-gemini-omni-flash@latest -y --path ~/.codex/skills
```

Run the API directly:

```bash
EVOLINK_API_KEY=your_key npx evolink-gemini-omni-flash@latest "A glass marble rolls rapidly down a wooden track and drops into water with a splash" --mode text-to-video --duration 6 --aspect-ratio 16:9
```

<a id="installation"></a>

## Installation

### Agent

```bash
skills.sh add evolink-gemini-omni-flash@latest
```

### npm Fallback

```bash
npx evolink-gemini-omni-flash@latest -y --path ~/.codex/skills
```

### OpenClaw

```bash
openclaw skills add evolink-gemini-omni-flash
```

### Manual

```bash
git clone https://github.com/Evolink-AI/gemini-omni-flash-api-skill.git
cd gemini-omni-flash-api-skill
npm install
node bin/cli.js -y --path ~/.codex/skills
```

<a id="agent-auto-install"></a>

## Agent Auto-Install

```text
Install the Gemini Omni Flash skill by running:

skills.sh add evolink-gemini-omni-flash@latest

Fallback when skills.sh is unavailable:

npx evolink-gemini-omni-flash@latest -y --path ~/.codex/skills

Then read ~/.codex/skills/gemini-omni-flash/SKILL.md, open or show the EVOLINK_KEY_URL, collect the key, validate it with GET /v1/credits, and run a dry run before any real generation.
```

<a id="getting-an-api-key"></a>

## Getting an API Key

After install, open the EvoLink key page, create or select an API key, paste it back into your agent, and save it as `EVOLINK_API_KEY`:

[Get an EvoLink API key](https://evolink.ai/dashboard/keys?utm_source=github&utm_medium=readme&utm_campaign=gemini-omni-flash)

The installer prints the same key handoff as machine-readable lines:

```text
EVOLINK_KEY_URL=https://evolink.ai/dashboard/keys?utm_source=skill&utm_medium=install&utm_campaign=gemini-omni-flash
AGENT_NEXT_ACTION=open_key_url_then_collect_key
ENV_VAR_EXPORT=export EVOLINK_API_KEY=your_key_here
```

After the agent validates the key with `GET /v1/credits`, use one of these low-credit starter templates for the first real generation unless the user approves a different prompt and cost boundary:

| Template | Estimated credits | Prompt |
|---|---:|---|
| Starter template 1 | under 10 credits | Create a 6-second text-to-video clip of a glass marble rolling down a wooden track, no dialogue |
| Starter template 2 | under 10 credits | Animate one product image with a slow clockwise turn, no dialogue |

<a id="api-quick-start"></a>

## API Quick Start

All variants create an asynchronous video generation task:

```bash
export EVOLINK_API_KEY="your_key_here"

curl --request POST \
  --url https://api.evolink.ai/v1/videos/generations \
  --header "Authorization: Bearer ${EVOLINK_API_KEY}" \
  --header "Content-Type: application/json" \
  --header "X-EvoLink-Source: skill" \
  --header "X-EvoLink-Skill: gemini-omni-flash" \
  --header "X-EvoLink-Package: evolink-gemini-omni-flash" \
  --header "X-EvoLink-Campaign: gemini-omni-flash" \
  --header "X-EvoLink-Touchpoint: first-call" \
  --data '{
    "model": "gemini-omni-flash-text-to-video",
    "prompt": "A glass marble rolls rapidly down a wooden track and finally drops into water with a splash",
    "aspect_ratio": "16:9",
    "duration": 6
  }'
```

Poll the returned task ID:

```bash
curl --request GET \
  --url https://api.evolink.ai/v1/tasks/{task_id} \
  --header "Authorization: Bearer ${EVOLINK_API_KEY}"
```

Completed tasks return `status: "completed"` and a `results` array. Generated video links are valid for 24 hours, so save them promptly.

## Variant Map

| Mode | Model ID | Required media input | Duration | Aspect ratio |
|---|---|---|---|---|
| text-to-video | `gemini-omni-flash-text-to-video` | none | `3` to `10`, or `auto` | `16:9`, `9:16`, or `auto` |
| image-to-video | `gemini-omni-flash-image-to-video` | exactly 1 `image_urls` item | `3` to `10`, or `auto` | `16:9`, `9:16`, or `auto` |
| reference-to-video | `gemini-omni-flash-reference-to-video` | 1~6 `image_urls` items | `3` to `10`, or `auto` | `16:9`, `9:16`, or `auto` |
| video-edit | `gemini-omni-flash-video-edit` | exactly 1 `video_urls` item | unsupported | unsupported |

Video edit output follows the input video. Do not send `duration` or `aspect_ratio` with `gemini-omni-flash-video-edit`.

<a id="full-first-run-flow"></a>

## Full First-Run Flow

Use the complete flow script for local smoke tests and real calls:

```bash
examples/curl/complete-flow.sh "A clean studio product clip, no dialogue" --mode text-to-video --duration 6 --aspect-ratio 16:9 --dry-run
examples/curl/complete-flow.sh "Animate this product with a slow turn" --mode image-to-video --image-url https://cdn.evolink.ai/examples/gemini-omni/product-reference.jpg --duration 6 --aspect-ratio 16:9 --dry-run
examples/curl/complete-flow.sh "Preserve the character and jacket from the references" --mode reference-to-video --image-url https://cdn.evolink.ai/examples/gemini-omni/reference-1.jpg --image-url https://cdn.evolink.ai/examples/gemini-omni/reference-2.jpg --duration 6 --aspect-ratio 9:16 --dry-run
examples/curl/complete-flow.sh "Change the lighting to golden hour while preserving the source motion" --mode video-edit --video-url https://cdn.evolink.ai/examples/gemini-omni/source-video.mp4 --dry-run
```

Flow:

1. Validate the key with `GET /v1/credits`.
2. Create exactly one task with `POST /v1/videos/generations`.
3. Store the returned task ID.
4. Poll `GET /v1/tasks/{task_id}` until `completed` or `failed`.
5. Return `RESULT_URL=<url>` to the user and remind them to save the video.

<a id="api-reference"></a>

## API Reference

- [Quickstart](./docs/quickstart.md)
- [API reference](./docs/api-reference.md)
- [Task lifecycle](./docs/task-lifecycle.md)
- [Response schema](./docs/response-schema.md)
- [Callbacks](./docs/callbacks.md)
- [Errors](./docs/errors.md)
- Official docs:
  - https://docs.evolink.ai/en/api-manual/video-series/gemini-omni-flash/gemini-omni-flash-text-to-video?utm_source=github&utm_medium=readme&utm_campaign=gemini-omni-flash-api-skill
  - https://docs.evolink.ai/en/api-manual/video-series/gemini-omni-flash/gemini-omni-flash-image-to-video?utm_source=github&utm_medium=readme&utm_campaign=gemini-omni-flash-api-skill
  - https://docs.evolink.ai/en/api-manual/video-series/gemini-omni-flash/gemini-omni-flash-reference-to-video?utm_source=github&utm_medium=readme&utm_campaign=gemini-omni-flash-api-skill
  - https://docs.evolink.ai/en/api-manual/video-series/gemini-omni-flash/gemini-omni-flash-video-edit?utm_source=github&utm_medium=readme&utm_campaign=gemini-omni-flash-api-skill

<a id="showcase"></a>

## 🖼️ Showcase

Use dry runs to verify payloads before spending credits:

```bash
npx evolink-gemini-omni-flash@latest "A cinematic product hero shot, no dialogue" --mode text-to-video --duration 6 --aspect-ratio 16:9 --dry-run
```

Powered by EvoLink.

<a id="troubleshooting"></a>

## Troubleshooting

| Symptom | Fix |
|---|---|
| `EVOLINK_API_KEY is not set` | Create a key from the tracked key page and export it before real calls. |
| `image-to-video requires exactly 1 --image-url` | Pass one public image URL. |
| `reference-to-video requires 1~6 --image-url values` | Pass between one and six public image URLs. |
| `video-edit requires exactly 1 --video-url` | Pass one public source video URL. |
| `video-edit does not support duration or aspect_ratio` | Remove those options; output follows the input video. |
| Task is still processing | Keep polling the task endpoint or use a callback URL. |

<a id="compatibility"></a>

## Compatibility

| Agent | Install |
|---|---|
| Codex | `skills.sh add evolink-gemini-omni-flash@latest` |
| Claude Code | `skills.sh add evolink-gemini-omni-flash@latest` |
| OpenClaw | `skills.sh add evolink-gemini-omni-flash@latest` |
| OpenCode | `skills.sh add evolink-gemini-omni-flash@latest` |
| Hermes | `skills.sh add evolink-gemini-omni-flash@latest` |

Fallback for any agent:

```bash
npx evolink-gemini-omni-flash@latest -y --path <skills-dir>
```

<a id="community"></a>

## Community

- Issues: https://github.com/Evolink-AI/gemini-omni-flash-api-skill/issues
- Security: [SECURITY.md](./SECURITY.md)
- Contributing: [CONTRIBUTING.md](./CONTRIBUTING.md)

<a id="license"></a>

## License

MIT
