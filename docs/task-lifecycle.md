# Task Lifecycle

Gemini Omni Flash uses asynchronous task processing for text-to-video, image-to-video, reference-to-video, and video-edit.

1. Create a task with `POST /v1/videos/generations`.
2. Store the returned task `id`.
3. Poll `GET /v1/tasks/{task_id}` until `completed` or `failed`.
4. Save generated video URLs promptly because result links are valid for 24 hours.

## Statuses

| Status | Meaning |
|---|---|
| `pending` | Task has been accepted. |
| `processing` | Video generation or editing is running. |
| `completed` | Results are ready. |
| `failed` | The task failed; inspect the error body. |

## Variant Notes

- `gemini-omni-flash-text-to-video` requires only `prompt`.
- `gemini-omni-flash-image-to-video` requires exactly 1 `image_urls` item.
- `gemini-omni-flash-reference-to-video` requires 1~6 `image_urls` items.
- `gemini-omni-flash-video-edit` requires exactly 1 `video_urls` item and does not support `duration` or `aspect_ratio`.

## Polling Discipline

Use a maximum attempt count and sleep interval. The example scripts default to 120 attempts with a 3 second interval. Do not create duplicate tasks automatically after a timeout because retries can spend additional credits.
