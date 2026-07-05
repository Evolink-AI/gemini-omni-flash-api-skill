---
name: gemini-omni-flash
description: Generate and edit Gemini Omni Flash videos through EvoLink across text-to-video, image-to-video, reference-to-video, and video-edit modes, including API key setup, non-generating key validation, task polling, and result URL handling.
homepage: https://github.com/Evolink-AI/gemini-omni-flash-api-skill
metadata: {"openclaw":{"homepage":"https://github.com/Evolink-AI/gemini-omni-flash-api-skill","requires":{"bins":["jq","curl"],"env":["EVOLINK_API_KEY"]},"primaryEnv":"EVOLINK_API_KEY"}}
---

# Gemini Omni Flash

Use this skill when the user wants Gemini Omni Flash video generation or editing through EvoLink.

## Modes

| Mode | Model ID | Required input | Unsupported parameters |
|---|---|---|---|
| text-to-video | `gemini-omni-flash-text-to-video` | `prompt` | None |
| image-to-video | `gemini-omni-flash-image-to-video` | `prompt`, exactly 1 `image_urls` item | None |
| reference-to-video | `gemini-omni-flash-reference-to-video` | `prompt`, 1~6 `image_urls` items | None |
| video-edit | `gemini-omni-flash-video-edit` | `prompt`, exactly 1 `video_urls` item | `duration`, `aspect_ratio` |

All modes use `POST https://api.evolink.ai/v1/videos/generations` and poll with `GET https://api.evolink.ai/v1/tasks/{task_id}`.

## When To Use

Activate this skill when the user asks to:

- generate a Gemini Omni Flash text-to-video clip
- animate one image into a video
- use multiple reference images to create a video
- edit an existing video with Gemini Omni Flash
- test or install the Gemini Omni Flash EvoLink API skill

Do not use this skill for text chat, image-only generation, pricing-only questions, or unrelated model comparisons.

## Setup

All paths are relative to the directory containing this `SKILL.md`.

```text
SKILL_DIR = directory containing this SKILL.md
SCRIPT = {SKILL_DIR}/scripts/gemini-omni-flash.sh
```

Before creating a generation task:

1. Check whether `EVOLINK_API_KEY` is set.
2. If missing, send the user to https://evolink.ai/dashboard/keys?utm_source=skill&utm_medium=install&utm_campaign=gemini-omni-flash.
3. Ask the user to paste the key back.
4. Save it as `EVOLINK_API_KEY` for the current session.
5. Validate it with `GET https://api.evolink.ai/v1/credits`. This is a non-generating endpoint and does not spend generation credits.
6. After validation succeeds, tell the user: `The skill is ready.`
7. For the first real call, default to one of the starter templates below unless the user explicitly approves a different prompt and cost boundary.

Starter templates for the first real call:

| Template | Estimated credits | Use when |
|---|---:|---|
| Starter template 1 | under 10 credits | The user wants a safe text-to-video smoke test: `Create a 6-second text-to-video clip of a glass marble rolling down a wooden track, no dialogue`. |
| Starter template 2 | under 10 credits | The user has one public product image URL: `Animate one product image with a slow clockwise turn, no dialogue`. |

## Input Selection

Choose the mode from the user's request:

- No media input: use `--mode text-to-video`.
- One source image to animate: use `--mode image-to-video --image-url <url>`.
- Character/product/style references from 1 to 6 images: use `--mode reference-to-video --image-url <url> ...`.
- One source video to edit: use `--mode video-edit --video-url <url>`.

Ask for all missing required media URLs in one message. Do not ask for optional parameters unless the user needs control; use defaults when they say "default is fine" or provide only a prompt.

## Prompt Shaping

Before calling the script, turn rough user intent into one concise, model-ready video prompt. Preserve the user's subject and constraints, then add only missing production details needed for a coherent short clip:

- opening frame
- main action over time
- camera movement
- subject movement
- background movement or ambience
- ending frame
- audio expectation, such as ambient sound, no dialogue, or natural scene sound
- continuity constraints for products, characters, colors, and environments

For `image-to-video` and `reference-to-video`, preserve visual identity from the image URLs. For `video-edit`, describe the edit operation while preserving the source video's core subject and timing.

## Execution

Run exactly one task per user request. Once the script prints `TASK_SUBMITTED`, do not retry unless the user explicitly asks; retrying can spend additional credits.

Text-to-video dry run:

```bash
{SKILL_DIR}/scripts/gemini-omni-flash.sh "A clean studio product video of a compact camera rotating on a glass plinth, no dialogue" --mode text-to-video --duration 6 --aspect-ratio 16:9 --dry-run
```

Image-to-video dry run:

```bash
{SKILL_DIR}/scripts/gemini-omni-flash.sh "Animate the product with a slow clockwise turn and soft studio reflections, no dialogue" --mode image-to-video --image-url https://cdn.evolink.ai/examples/gemini-omni/product-reference.jpg --duration 6 --aspect-ratio 16:9 --dry-run
```

Reference-to-video dry run:

```bash
{SKILL_DIR}/scripts/gemini-omni-flash.sh "Create a short fashion campaign clip preserving the character and jacket from the references, no text on screen" --mode reference-to-video --image-url https://cdn.evolink.ai/examples/gemini-omni/reference-1.jpg --image-url https://cdn.evolink.ai/examples/gemini-omni/reference-2.jpg --duration 6 --aspect-ratio 9:16 --dry-run
```

Video-edit dry run:

```bash
{SKILL_DIR}/scripts/gemini-omni-flash.sh "Change the scene to golden hour lighting, keep the camera motion and subject identity, no dialogue" --mode video-edit --video-url https://cdn.evolink.ai/examples/gemini-omni/source-video.mp4 --dry-run
```

## Output Protocol

Parse these stdout/stderr lines:

| Line | Meaning | Action |
|---|---|---|
| `DRY_RUN:` | No API call was made | Show the payload and say no credits were spent. |
| `TASK_SUBMITTED: task_id=<id> model=<model>` | Create request succeeded | Tell the user the task started and keep polling. |
| `STATUS_UPDATE: status=<status> progress=<n>` | Task is pending or processing | Briefly relay progress if useful. |
| `RESULT_URL=<url>` | Task completed | Give the URL and remind the user to save the video because links expire. |
| `ELAPSED=<Ns>` | Task completed | Mention elapsed time if useful. |
| `ERROR:` | Request or task failed | Show the message and suggest the specific fix. |
| `POLL_TIMEOUT:` | Local polling expired | Tell the user the task may still finish and preserve the task ID. |

## API Facts

- Create endpoint: `POST https://api.evolink.ai/v1/videos/generations`
- Task endpoint: `GET https://api.evolink.ai/v1/tasks/{task_id}`
- Lifecycle: asynchronous
- Result retention: generated video URLs are valid for 24 hours
- Duration for generation modes: integer seconds from `3` to `10`, or `auto`
- Aspect ratio for generation modes: `16:9`, `9:16`, or `auto`
- Video edit output follows the input video and does not support `duration` or `aspect_ratio`

## Safety

- Never invent a generated URL. Only report `RESULT_URL` emitted by the task response.
- Do not log or expose the user's API key.
- Validate keys with `/v1/credits` before any real generation.
- Use `--dry-run` for local smoke tests and demos.
