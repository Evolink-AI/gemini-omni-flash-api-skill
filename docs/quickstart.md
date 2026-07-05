# Quickstart

Install the skill:

```bash
skills.sh add evolink-gemini-omni-flash@latest
```

Fallback:

```bash
npx evolink-gemini-omni-flash@latest -y --path ~/.codex/skills
```

Set your API key:

```bash
export EVOLINK_API_KEY="your_key_here"
```

Run dry runs for each Gemini Omni Flash variant:

```bash
npx evolink-gemini-omni-flash@latest "A cinematic product clip, no dialogue" --mode text-to-video --duration 6 --aspect-ratio 16:9 --dry-run
npx evolink-gemini-omni-flash@latest "Animate this product with a slow turn" --mode image-to-video --image-url https://cdn.evolink.ai/examples/gemini-omni/product-reference.jpg --duration 6 --aspect-ratio 16:9 --dry-run
npx evolink-gemini-omni-flash@latest "Preserve this character and outfit" --mode reference-to-video --image-url https://cdn.evolink.ai/examples/gemini-omni/reference-1.jpg --image-url https://cdn.evolink.ai/examples/gemini-omni/reference-2.jpg --duration 6 --aspect-ratio 9:16 --dry-run
npx evolink-gemini-omni-flash@latest "Change the lighting to golden hour" --mode video-edit --video-url https://cdn.evolink.ai/examples/gemini-omni/source-video.mp4 --dry-run
```

Remove `--dry-run` for one approved real task after validating the key with `GET /v1/credits`.
