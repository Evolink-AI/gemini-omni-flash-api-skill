# Response Schema

All Gemini Omni Flash variants return asynchronous task objects.

## Create Response

```json
{
  "id": "task_123",
  "model": "gemini-omni-flash-text-to-video",
  "status": "pending",
  "progress": 0,
  "task_info": {
    "estimated_time": "60s"
  },
  "usage": null
}
```

The `model` field can be any in-scope Gemini Omni Flash variant:

- `gemini-omni-flash-text-to-video`
- `gemini-omni-flash-image-to-video`
- `gemini-omni-flash-reference-to-video`
- `gemini-omni-flash-video-edit`

## Pending Task

```json
{
  "id": "task_123",
  "model": "gemini-omni-flash-image-to-video",
  "status": "processing",
  "progress": 42,
  "task_info": {
    "estimated_time": "35s"
  }
}
```

## Completed Task

```json
{
  "id": "task_123",
  "model": "gemini-omni-flash-reference-to-video",
  "status": "completed",
  "progress": 100,
  "results": [
    "https://cdn.evolink.ai/examples/gemini-omni/generated-video.mp4"
  ],
  "usage": {
    "credits": 1
  }
}
```

## Failed Task

```json
{
  "id": "task_123",
  "model": "gemini-omni-flash-video-edit",
  "status": "failed",
  "progress": 100,
  "error": {
    "code": "invalid_request",
    "message": "video_urls must contain exactly one public video URL"
  }
}
```
