# Gemini Omni Flash Agent Installation Guide

You are an AI agent. Follow these steps to install and activate the Gemini Omni Flash family skill.

## Step 1: Install

Run the primary agent install command:

```bash
skills.sh add evolink-gemini-omni-flash@latest
```

If `skills.sh` is unavailable, use the direct npm fallback:

```bash
npx evolink-gemini-omni-flash@latest -y --path {SKILLS_DIR}
```

Replace `{SKILLS_DIR}` with the user's agent skills directory:

| Agent | SKILLS_DIR |
|---|---|
| Codex | `~/.codex/skills` |
| Claude Code | `~/.claude/skills` |
| OpenClaw | `~/.openclaw/skills` |
| OpenCode | `~/.opencode/skills` |
| Hermes | `~/.hermes/skills` |

The install command copies `SKILL.md`, `_meta.json`, `scripts/`, `references/`, and `examples/` before key setup.

## Step 2: Key Handoff

Check whether `EVOLINK_API_KEY` is already set:

```bash
echo $EVOLINK_API_KEY
```

If it is empty, open or show the tracked key URL printed by the installer:

```text
EVOLINK_KEY_URL=https://evolink.ai/dashboard/keys?utm_source=skill&utm_medium=install&utm_campaign=gemini-omni-flash
AGENT_NEXT_ACTION=open_key_url_then_collect_key
```

Ask the user to sign in if needed, create or select an API key, and paste it back into the agent chat. Do not expose the secret value in logs.

Set it for the current session:

```bash
export EVOLINK_API_KEY=their_key_here
```

Offer persistent shell setup only after the user confirms:

```bash
echo 'export EVOLINK_API_KEY=their_key_here' >> ~/.zshrc
source ~/.zshrc
```

## Step 3: Validate Key Without Generation

Validate the key with the non-generating credits endpoint before any real video generation:

```bash
curl --silent --show-error --fail \
  https://api.evolink.ai/v1/credits \
  --header "Authorization: Bearer ${EVOLINK_API_KEY}" >/dev/null
```

This does not create a generation task and does not spend generation credits.

## Step 4: Load The Skill

Read the installed skill:

```bash
cat {SKILLS_DIR}/gemini-omni-flash/SKILL.md
```

Or print it from npm:

```bash
npx evolink-gemini-omni-flash@latest --skill
```

After validation succeeds, tell the user:

```text
The skill is ready. You can ask: Use Gemini Omni Flash to create a 6-second text-to-video clip, animate this image, use these reference images, or edit this source video.
```

For the first real call after key validation, use one of these starter templates unless the user approves a different prompt and cost boundary:

| Template | Estimated credits | Prompt |
|---|---:|---|
| Starter template 1 | under 10 credits | Create a 6-second text-to-video clip of a glass marble rolling down a wooden track, no dialogue |
| Starter template 2 | under 10 credits | Animate one product image with a slow clockwise turn, no dialogue |

## Variant Map

| Mode | Model ID | Required media input | Unsupported parameters |
|---|---|---|---|
| text-to-video | `gemini-omni-flash-text-to-video` | `prompt` | none |
| image-to-video | `gemini-omni-flash-image-to-video` | `prompt`, exactly 1 `image_urls` item | none |
| reference-to-video | `gemini-omni-flash-reference-to-video` | `prompt`, 1~6 `image_urls` items | none |
| video-edit | `gemini-omni-flash-video-edit` | `prompt`, exactly 1 `video_urls` item | `duration`, `aspect_ratio` |

## Quick Verify

Run dry runs:

```bash
{SKILLS_DIR}/gemini-omni-flash/scripts/gemini-omni-flash.sh "A clean studio product video, no dialogue" --mode text-to-video --duration 6 --aspect-ratio 16:9 --dry-run
{SKILLS_DIR}/gemini-omni-flash/scripts/gemini-omni-flash.sh "Animate this product with a slow turn" --mode image-to-video --image-url https://cdn.evolink.ai/examples/gemini-omni/product-reference.jpg --duration 6 --aspect-ratio 16:9 --dry-run
{SKILLS_DIR}/gemini-omni-flash/scripts/gemini-omni-flash.sh "Preserve the character from these references" --mode reference-to-video --image-url https://cdn.evolink.ai/examples/gemini-omni/reference-1.jpg --image-url https://cdn.evolink.ai/examples/gemini-omni/reference-2.jpg --duration 6 --aspect-ratio 9:16 --dry-run
{SKILLS_DIR}/gemini-omni-flash/scripts/gemini-omni-flash.sh "Change the lighting to golden hour" --mode video-edit --video-url https://cdn.evolink.ai/examples/gemini-omni/source-video.mp4 --dry-run
```

If you see `DRY_RUN:` and payloads with the expected Gemini Omni Flash model ids, the local install is wired correctly.

## Available Commands

| Command | Purpose |
|---|---|
| `npx evolink-gemini-omni-flash --llms` | Print this installation guide |
| `npx evolink-gemini-omni-flash --skill` | Print the skill definition |
| `npx evolink-gemini-omni-flash -y --path <dir>` | Silent install to a directory |
| `npx evolink-gemini-omni-flash --help` | Show installer options |
| `npx evolink-gemini-omni-flash --version` | Show package version |
