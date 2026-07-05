#!/usr/bin/env bash
set -euo pipefail

PROMPT="${1:-A cinematic wide shot of a glass greenhouse at sunrise, soft fog rolling across the floor, slow camera push in, warm natural light.}"
MODE="text-to-video"
DURATION="10"
ASPECT_RATIO="16:9"
CALLBACK_URL=""
TOUCHPOINT="first-call"
DRY_RUN=0
MAX_ATTEMPTS=120
SLEEP_SECONDS=3
DURATION_SET=0
ASPECT_RATIO_SET=0
IMAGE_URLS=()
VIDEO_URLS=()

shift || true
while [ "$#" -gt 0 ]; do
  case "$1" in
    --mode)
      MODE="${2:?Missing value for --mode}"
      shift 2
      ;;
    --image-url)
      IMAGE_URLS+=("${2:?Missing value for --image-url}")
      shift 2
      ;;
    --video-url)
      VIDEO_URLS+=("${2:?Missing value for --video-url}")
      shift 2
      ;;
    --duration)
      DURATION="${2:?Missing value for --duration}"
      DURATION_SET=1
      shift 2
      ;;
    --aspect-ratio)
      ASPECT_RATIO="${2:?Missing value for --aspect-ratio}"
      ASPECT_RATIO_SET=1
      shift 2
      ;;
    --callback-url)
      CALLBACK_URL="${2:?Missing value for --callback-url}"
      shift 2
      ;;
    --touchpoint)
      TOUCHPOINT="${2:?Missing value for --touchpoint}"
      shift 2
      ;;
    --max-attempts)
      MAX_ATTEMPTS="${2:?Missing value for --max-attempts}"
      shift 2
      ;;
    --sleep-seconds)
      SLEEP_SECONDS="${2:?Missing value for --sleep-seconds}"
      shift 2
      ;;
    --dry-run)
      DRY_RUN=1
      shift
      ;;
    --help|-h)
      cat <<'HELP'
Usage:
  complete-flow.sh "prompt" --mode text-to-video [--duration 3-10|auto] [--aspect-ratio 16:9|9:16|auto] [--dry-run]
  complete-flow.sh "prompt" --mode image-to-video --image-url https://cdn.evolink.ai/examples/gemini-omni/image.jpg [--duration 3-10|auto] [--aspect-ratio 16:9|9:16|auto] [--dry-run]
  complete-flow.sh "prompt" --mode reference-to-video --image-url img1 --image-url img2 ... [--duration 3-10|auto] [--aspect-ratio 16:9|9:16|auto] [--dry-run]
  complete-flow.sh "edit prompt" --mode video-edit --video-url https://cdn.evolink.ai/examples/gemini-omni/source-video.mp4 [--dry-run]

Modes:
  text-to-video       -> gemini-omni-flash-text-to-video
  image-to-video      -> gemini-omni-flash-image-to-video, requires exactly 1 image_url
  reference-to-video  -> gemini-omni-flash-reference-to-video, requires 1~6 image_urls
  video-edit          -> gemini-omni-flash-video-edit, requires exactly 1 video_url; duration and aspect_ratio are unsupported
HELP
      exit 0
      ;;
    *)
      printf 'ERROR: unknown option: %s\n' "$1" >&2
      exit 2
      ;;
  esac
done

case "$MODE" in
  text-to-video) MODEL="gemini-omni-flash-text-to-video" ;;
  image-to-video) MODEL="gemini-omni-flash-image-to-video" ;;
  reference-to-video) MODEL="gemini-omni-flash-reference-to-video" ;;
  video-edit) MODEL="gemini-omni-flash-video-edit" ;;
  *)
    printf 'ERROR: --mode must be text-to-video, image-to-video, reference-to-video, or video-edit\n' >&2
    exit 2
    ;;
esac

case "$MODE" in
  text-to-video)
    if [ "${#IMAGE_URLS[@]}" -ne 0 ] || [ "${#VIDEO_URLS[@]}" -ne 0 ]; then
      printf 'ERROR: text-to-video accepts prompt only; do not pass --image-url or --video-url\n' >&2
      exit 2
    fi
    ;;
  image-to-video)
    if [ "${#IMAGE_URLS[@]}" -ne 1 ]; then
      printf 'ERROR: image-to-video requires exactly 1 --image-url\n' >&2
      exit 2
    fi
    ;;
  reference-to-video)
    if [ "${#IMAGE_URLS[@]}" -lt 1 ] || [ "${#IMAGE_URLS[@]}" -gt 6 ]; then
      printf 'ERROR: reference-to-video requires 1~6 --image-url values\n' >&2
      exit 2
    fi
    ;;
  video-edit)
    if [ "${#VIDEO_URLS[@]}" -ne 1 ]; then
      printf 'ERROR: video-edit requires exactly 1 --video-url\n' >&2
      exit 2
    fi
    if [ "$DURATION_SET" -eq 1 ] || [ "$ASPECT_RATIO_SET" -eq 1 ]; then
      printf 'ERROR: video-edit does not support duration or aspect_ratio; output follows the input video\n' >&2
      exit 2
    fi
    ;;
esac

if [ "$MODE" != "video-edit" ]; then
  case "$ASPECT_RATIO" in
    "16:9"|"9:16"|"auto") ;;
    *)
      printf 'ERROR: --aspect-ratio must be 16:9, 9:16, or auto\n' >&2
      exit 2
      ;;
  esac

  if [ "$DURATION" != "auto" ]; then
    case "$DURATION" in
      ''|*[!0-9]*)
        printf 'ERROR: --duration must be an integer 3-10 or auto\n' >&2
        exit 2
        ;;
      *)
        if [ "$DURATION" -lt 3 ] || [ "$DURATION" -gt 10 ]; then
          printf 'ERROR: --duration must be between 3 and 10 seconds\n' >&2
          exit 2
        fi
        ;;
    esac
  fi
fi

IMAGE_JSON='[]'
VIDEO_JSON='[]'
if [ "${#IMAGE_URLS[@]}" -gt 0 ]; then
  IMAGE_JSON=$(printf '%s\n' "${IMAGE_URLS[@]}" | jq -R . | jq -s .)
fi
if [ "${#VIDEO_URLS[@]}" -gt 0 ]; then
  VIDEO_JSON=$(printf '%s\n' "${VIDEO_URLS[@]}" | jq -R . | jq -s .)
fi

PAYLOAD=$(jq -n \
  --arg model "$MODEL" \
  --arg prompt "$PROMPT" \
  --arg mode "$MODE" \
  --arg duration "$DURATION" \
  --arg aspect_ratio "$ASPECT_RATIO" \
  --arg callback_url "$CALLBACK_URL" \
  --argjson image_urls "$IMAGE_JSON" \
  --argjson video_urls "$VIDEO_JSON" \
  '{
    model: $model,
    prompt: $prompt
  }
  + (if $mode == "video-edit" then {} else {
    duration: (if $duration == "auto" then "auto" else ($duration | tonumber) end),
    aspect_ratio: $aspect_ratio
  } end)
  + (if ($image_urls | length) == 0 then {} else {image_urls: $image_urls} end)
  + (if ($video_urls | length) == 0 then {} else {video_urls: $video_urls} end)
  + (if $callback_url == "" then {} else {callback_url: $callback_url} end)')

if [ "$DRY_RUN" -eq 1 ]; then
  printf 'DRY_RUN: no API call was made\n'
  printf '%s\n' "$PAYLOAD" | jq .
  exit 0
fi

: "${EVOLINK_API_KEY:?Set EVOLINK_API_KEY first}"

REQUEST_STARTED=$(date +%s)
CREATE_BODY=$(mktemp)
CREATE_STATUS=$(curl --silent --show-error --request POST \
  --url "https://api.evolink.ai/v1/videos/generations" \
  --header "Authorization: Bearer ${EVOLINK_API_KEY}" \
  --header "Content-Type: application/json" \
  --header "X-EvoLink-Source: skill" \
  --header "X-EvoLink-Skill: gemini-omni-flash" \
  --header "X-EvoLink-Package: evolink-gemini-omni-flash" \
  --header "X-EvoLink-Campaign: gemini-omni-flash" \
  --header "X-EvoLink-Touchpoint: ${TOUCHPOINT}" \
  --data "$PAYLOAD" \
  --output "$CREATE_BODY" \
  --write-out "%{http_code}")

if [ "$CREATE_STATUS" -lt 200 ] || [ "$CREATE_STATUS" -ge 300 ]; then
  printf 'ERROR: create task failed http_status=%s\n' "$CREATE_STATUS" >&2
  cat "$CREATE_BODY" >&2
  rm -f "$CREATE_BODY"
  exit 1
fi

CREATE_RESPONSE=$(cat "$CREATE_BODY")
rm -f "$CREATE_BODY"
TASK_ID=$(printf '%s' "$CREATE_RESPONSE" | jq -r '.id // empty')
if [ -z "$TASK_ID" ]; then
  printf 'ERROR: create task response did not include id\n%s\n' "$CREATE_RESPONSE" >&2
  exit 1
fi

ESTIMATED=$(printf '%s' "$CREATE_RESPONSE" | jq -r '.task_info.estimated_time // empty')
printf 'TASK_SUBMITTED: task_id=%s model=%s estimated=%s\n' "$TASK_ID" "$MODEL" "${ESTIMATED:-unknown}"

for attempt in $(seq 1 "$MAX_ATTEMPTS"); do
  TASK_BODY=$(mktemp)
  TASK_STATUS_CODE=$(curl --silent --show-error --request GET \
    --url "https://api.evolink.ai/v1/tasks/${TASK_ID}" \
    --header "Authorization: Bearer ${EVOLINK_API_KEY}" \
    --header "X-EvoLink-Source: skill" \
    --header "X-EvoLink-Skill: gemini-omni-flash" \
    --header "X-EvoLink-Package: evolink-gemini-omni-flash" \
    --header "X-EvoLink-Campaign: gemini-omni-flash" \
    --header "X-EvoLink-Touchpoint: ${TOUCHPOINT}" \
    --output "$TASK_BODY" \
    --write-out "%{http_code}")

  if [ "$TASK_STATUS_CODE" -lt 200 ] || [ "$TASK_STATUS_CODE" -ge 300 ]; then
    printf 'ERROR: poll failed http_status=%s task_id=%s\n' "$TASK_STATUS_CODE" "$TASK_ID" >&2
    cat "$TASK_BODY" >&2
    rm -f "$TASK_BODY"
    exit 1
  fi

  TASK=$(cat "$TASK_BODY")
  rm -f "$TASK_BODY"
  STATUS=$(printf '%s' "$TASK" | jq -r '.status // empty')
  PROGRESS=$(printf '%s' "$TASK" | jq -r '.progress // 0')

  if [ "$STATUS" = "completed" ]; then
    RESULT=$(printf '%s' "$TASK" | jq -r '.results[0] // .result_url // .url // .file_url // .output_url // .result_data.url // empty')
    ELAPSED=$(( $(date +%s) - REQUEST_STARTED ))
    printf '%s\n' "$TASK" | jq .
    if [ -n "$RESULT" ]; then
      printf 'RESULT_URL=%s\n' "$RESULT"
    fi
    printf 'ELAPSED=%ss\n' "$ELAPSED"
    exit 0
  fi

  if [ "$STATUS" = "failed" ]; then
    printf 'ERROR: task failed task_id=%s\n%s\n' "$TASK_ID" "$TASK" >&2
    exit 1
  fi

  printf 'STATUS_UPDATE: status=%s progress=%s attempt=%s/%s\n' "${STATUS:-unknown}" "$PROGRESS" "$attempt" "$MAX_ATTEMPTS"
  sleep "$SLEEP_SECONDS"
done

printf 'POLL_TIMEOUT: task_id=%s dashboard=https://evolink.ai/dashboard/keys?utm_source=skill&utm_medium=install&utm_campaign=gemini-omni-flash\n' "$TASK_ID" >&2
exit 1
