# API Reference

Gemini Omni Flash uses EvoLink's asynchronous video endpoint for all supported variants.

## Endpoint

`POST https://api.evolink.ai/v1/videos/generations`

Poll with:

`GET https://api.evolink.ai/v1/tasks/{task_id}`

## Required Headers

| Header | Value |
|---|---|
| `Authorization` | `Bearer ${EVOLINK_API_KEY}` |
| `Content-Type` | `application/json` |
| `X-EvoLink-Source` | `skill` |
| `X-EvoLink-Skill` | `gemini-omni-flash` |
| `X-EvoLink-Package` | `evolink-gemini-omni-flash` |
| `X-EvoLink-Campaign` | `gemini-omni-flash` |
| `X-EvoLink-Touchpoint` | `first-call` or `subsequent-call` |

## Variant Map

| Mode | Model ID | Required media input | Unsupported parameters | Docs URL |
|---|---|---|---|---|
| text-to-video | `gemini-omni-flash-text-to-video` | none | none | https://docs.evolink.ai/en/api-manual/video-series/gemini-omni-flash/gemini-omni-flash-text-to-video?utm_source=github&utm_medium=docs&utm_campaign=gemini-omni-flash-api-skill&utm_content=text_to_video_docs |
| image-to-video | `gemini-omni-flash-image-to-video` | exactly 1 `image_urls` item | none | https://docs.evolink.ai/en/api-manual/video-series/gemini-omni-flash/gemini-omni-flash-image-to-video?utm_source=github&utm_medium=docs&utm_campaign=gemini-omni-flash-api-skill&utm_content=image_to_video_docs |
| reference-to-video | `gemini-omni-flash-reference-to-video` | 1~6 `image_urls` items | none | https://docs.evolink.ai/en/api-manual/video-series/gemini-omni-flash/gemini-omni-flash-reference-to-video?utm_source=github&utm_medium=docs&utm_campaign=gemini-omni-flash-api-skill&utm_content=reference_to_video_docs |
| video-edit | `gemini-omni-flash-video-edit` | exactly 1 `video_urls` item | `duration`, `aspect_ratio` | https://docs.evolink.ai/en/api-manual/video-series/gemini-omni-flash/gemini-omni-flash-video-edit?utm_source=github&utm_medium=docs&utm_campaign=gemini-omni-flash-api-skill&utm_content=video_edit_docs |

## Text-to-Video

```json
{
  "model": "gemini-omni-flash-text-to-video",
  "prompt": "A glass marble rolls rapidly down a wooden track and drops into water with a splash",
  "aspect_ratio": "16:9",
  "duration": 6
}
```

## Image-to-Video

```json
{
  "model": "gemini-omni-flash-image-to-video",
  "prompt": "Animate the product with a slow clockwise turn and soft studio reflections, no dialogue",
  "image_urls": ["https://cdn.evolink.ai/examples/gemini-omni/product-reference.jpg"],
  "aspect_ratio": "16:9",
  "duration": 6
}
```

## Reference-to-Video

```json
{
  "model": "gemini-omni-flash-reference-to-video",
  "prompt": "Create a short fashion campaign clip preserving the character and jacket from the references",
  "image_urls": [
    "https://cdn.evolink.ai/examples/gemini-omni/reference-1.jpg",
    "https://cdn.evolink.ai/examples/gemini-omni/reference-2.jpg"
  ],
  "aspect_ratio": "9:16",
  "duration": 6
}
```

## Video Edit

```json
{
  "model": "gemini-omni-flash-video-edit",
  "prompt": "Change the scene to golden hour lighting while keeping the camera motion and subject identity",
  "video_urls": ["https://cdn.evolink.ai/examples/gemini-omni/source-video.mp4"]
}
```

Video edit does not support `duration` or `aspect_ratio`; output follows the input video.
