# Gemini Omni Flash API Skill

Install an agent skill and run the Gemini Omni Flash video family through EvoLink.

This package covers `gemini-omni-flash-text-to-video`, `gemini-omni-flash-image-to-video`, `gemini-omni-flash-reference-to-video`, and `gemini-omni-flash-video-edit`.

## Install

Primary agent install:

```bash
skills.sh add evolink-gemini-omni-flash@latest
```

Fallback direct install:

```bash
npx evolink-gemini-omni-flash@latest -y --path ~/.codex/skills
```

Get an EvoLink API key before the first real generation:

[Get an EvoLink API key](https://evolink.ai/dashboard/keys?utm_source=npm&utm_medium=package&utm_campaign=gemini-omni-flash)

After validating the key with `GET /v1/credits`, use one of these first-call starter templates unless the user approves a different prompt and cost boundary:

| Template | Estimated credits | Prompt |
|---|---:|---|
| Starter template 1 | under 10 credits | Create a 6-second text-to-video clip of a glass marble rolling down a wooden track, no dialogue |
| Starter template 2 | under 10 credits | Animate one product image with a slow clockwise turn, no dialogue |

## Dry Runs

```bash
npx evolink-gemini-omni-flash@latest "A clean studio product video, no dialogue" --mode text-to-video --duration 6 --aspect-ratio 16:9 --dry-run
npx evolink-gemini-omni-flash@latest "Animate this product with a slow turn" --mode image-to-video --image-url https://cdn.evolink.ai/examples/gemini-omni/product-reference.jpg --duration 6 --aspect-ratio 16:9 --dry-run
npx evolink-gemini-omni-flash@latest "Preserve the character from the references" --mode reference-to-video --image-url https://cdn.evolink.ai/examples/gemini-omni/reference-1.jpg --image-url https://cdn.evolink.ai/examples/gemini-omni/reference-2.jpg --duration 6 --aspect-ratio 9:16 --dry-run
npx evolink-gemini-omni-flash@latest "Change the lighting to golden hour" --mode video-edit --video-url https://cdn.evolink.ai/examples/gemini-omni/source-video.mp4 --dry-run
```

## Variant Map

| Mode | Model ID | Required media input | Unsupported parameters |
|---|---|---|---|
| text-to-video | `gemini-omni-flash-text-to-video` | none | none |
| image-to-video | `gemini-omni-flash-image-to-video` | exactly 1 `image_urls` item | none |
| reference-to-video | `gemini-omni-flash-reference-to-video` | 1~6 `image_urls` items | none |
| video-edit | `gemini-omni-flash-video-edit` | exactly 1 `video_urls` item | `duration`, `aspect_ratio` |

Installer runtime URLs use the install touchpoint. This npm page uses `utm_source=npm&utm_medium=package`.

## Documentation

- Model page: https://evolink.ai/gemini-omni?utm_source=npm&utm_medium=package&utm_campaign=gemini-omni-flash&utm_content=model_page
- GitHub repository: https://github.com/Evolink-AI/gemini-omni-flash-api-skill
