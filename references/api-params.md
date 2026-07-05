# Gemini Omni Flash Parameters

| Mode | Model ID | Required | Optional | Unsupported |
|---|---|---|---|---|
| text-to-video | `gemini-omni-flash-text-to-video` | `prompt` | `duration`, `aspect_ratio`, `callback_url` | none |
| image-to-video | `gemini-omni-flash-image-to-video` | `prompt`, exactly 1 `image_urls` item | `duration`, `aspect_ratio`, `callback_url` | none |
| reference-to-video | `gemini-omni-flash-reference-to-video` | `prompt`, 1~6 `image_urls` items | `duration`, `aspect_ratio`, `callback_url` | none |
| video-edit | `gemini-omni-flash-video-edit` | `prompt`, exactly 1 `video_urls` item | `callback_url` | `duration`, `aspect_ratio` |

Generation modes support `duration` as integer `3` to `10` or `auto`, and `aspect_ratio` as `16:9`, `9:16`, or `auto`.

Video edit output follows the input video and does not support duration or aspect ratio controls.
