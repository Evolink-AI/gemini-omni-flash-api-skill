# Errors

| Error | Cause | Fix |
|---|---|---|
| `401 Unauthorized` | Missing or invalid `EVOLINK_API_KEY`. | Create or select a key at https://evolink.ai/dashboard/keys?utm_source=github&utm_medium=readme&utm_campaign=gemini-omni-flash and export it. |
| `402` or quota error | Account lacks enough credits. | Add credits or choose a smaller approved test. |
| `400 invalid_request` | Payload does not match the selected Gemini Omni Flash variant. | Check the variant map and required fields. |
| `image-to-video requires exactly 1 --image-url` | Image-to-video input count is wrong. | Pass exactly one public image URL. |
| `reference-to-video requires 1~6 --image-url values` | Reference count is outside the supported range. | Pass one to six public image URLs. |
| `video-edit does not support duration or aspect_ratio` | Video edit output follows the input video. | Remove duration and aspect-ratio options. |
| `POLL_TIMEOUT` | Local polling expired before completion. | Preserve the task ID and continue polling manually. |

Use `--dry-run` to inspect payloads before making a real request.
