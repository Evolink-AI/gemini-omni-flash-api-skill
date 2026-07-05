# Callbacks

All Gemini Omni Flash modes can include an HTTPS `callback_url` when supported by the task endpoint. Do not use private or localhost callback URLs.

Example create payload:

```json
{
  "model": "gemini-omni-flash-image-to-video",
  "prompt": "Animate the product with a slow turn",
  "image_urls": ["https://cdn.evolink.ai/examples/gemini-omni/product-reference.jpg"],
  "duration": 6,
  "aspect_ratio": "16:9",
  "callback_url": "https://webhooks.evolink.ai/examples/video-task-completed"
}
```

Typical callback payload:

```json
{
  "id": "task_123",
  "model": "gemini-omni-flash-video-edit",
  "status": "completed",
  "results": ["https://cdn.evolink.ai/examples/gemini-omni/generated-video.mp4"]
}
```

Always keep polling support as a fallback because callback delivery can fail outside EvoLink's control.
