#!/usr/bin/env python3
"""Run Gemini Omni Flash family variants through EvoLink."""

import argparse
import json
import os
import sys
import time
from urllib import request, error

MODEL_BY_MODE = {
    "text-to-video": "gemini-omni-flash-text-to-video",
    "image-to-video": "gemini-omni-flash-image-to-video",
    "reference-to-video": "gemini-omni-flash-reference-to-video",
    "video-edit": "gemini-omni-flash-video-edit",
}


def parse_args():
    parser = argparse.ArgumentParser(description="Run Gemini Omni Flash family variants through EvoLink.")
    parser.add_argument("prompt")
    parser.add_argument("--mode", choices=MODEL_BY_MODE.keys(), default="text-to-video")
    parser.add_argument("--image-url", action="append", default=[])
    parser.add_argument("--video-url", action="append", default=[])
    parser.add_argument("--duration", default="10")
    parser.add_argument("--aspect-ratio", default="16:9")
    parser.add_argument("--callback-url", default="")
    parser.add_argument("--touchpoint", default="first-call")
    parser.add_argument("--dry-run", action="store_true")
    parser.add_argument("--max-attempts", type=int, default=120)
    parser.add_argument("--sleep-seconds", type=float, default=3)
    return parser.parse_args()


def build_payload(args):
    payload = {
        "model": MODEL_BY_MODE[args.mode],
        "prompt": args.prompt,
    }
    if args.mode == "text-to-video":
        if args.image_url or args.video_url:
            raise SystemExit("text-to-video accepts prompt only")
        payload["duration"] = int(args.duration) if args.duration != "auto" else "auto"
        payload["aspect_ratio"] = args.aspect_ratio
    elif args.mode == "image-to-video":
        if len(args.image_url) != 1:
            raise SystemExit("image-to-video requires exactly 1 --image-url")
        payload["image_urls"] = args.image_url
        payload["duration"] = int(args.duration) if args.duration != "auto" else "auto"
        payload["aspect_ratio"] = args.aspect_ratio
    elif args.mode == "reference-to-video":
        if not 1 <= len(args.image_url) <= 6:
            raise SystemExit("reference-to-video requires 1~6 --image-url values")
        payload["image_urls"] = args.image_url
        payload["duration"] = int(args.duration) if args.duration != "auto" else "auto"
        payload["aspect_ratio"] = args.aspect_ratio
    elif args.mode == "video-edit":
        if len(args.video_url) != 1:
            raise SystemExit("video-edit requires exactly 1 --video-url")
        if args.duration != "10" or args.aspect_ratio != "16:9":
            raise SystemExit("video-edit does not support duration or aspect_ratio")
        payload["video_urls"] = args.video_url
    if args.callback_url:
        payload["callback_url"] = args.callback_url
    return payload


def request_json(method, url, headers, body=None):
    data = json.dumps(body).encode() if body is not None else None
    req = request.Request(url, data=data, headers=headers, method=method)
    try:
        with request.urlopen(req, timeout=60) as resp:
            return resp.status, json.loads(resp.read().decode())
    except error.HTTPError as exc:
        detail = exc.read().decode()
        raise SystemExit(f"HTTP {exc.code}: {detail}") from exc


def main():
    args = parse_args()
    payload = build_payload(args)
    if args.dry_run:
        print("DRY_RUN: no API call was made")
        print(json.dumps(payload, indent=2))
        return

    api_key = os.environ.get("EVOLINK_API_KEY")
    if not api_key:
        raise SystemExit("Set EVOLINK_API_KEY first")

    headers = {
        "Authorization": f"Bearer {api_key}",
        "Content-Type": "application/json",
        "X-EvoLink-Source": "skill",
        "X-EvoLink-Skill": "gemini-omni-flash",
        "X-EvoLink-Package": "evolink-gemini-omni-flash",
        "X-EvoLink-Campaign": "gemini-omni-flash",
        "X-EvoLink-Touchpoint": args.touchpoint,
    }
    _, created = request_json("POST", "https://api.evolink.ai/v1/videos/generations", headers, payload)
    task_id = created.get("id")
    if not task_id:
        raise SystemExit(f"Create response did not include id: {created}")
    print(f"TASK_SUBMITTED: task_id={task_id} model={payload['model']}")

    for attempt in range(1, args.max_attempts + 1):
        _, task = request_json("GET", f"https://api.evolink.ai/v1/tasks/{task_id}", headers)
        status = task.get("status")
        if status == "completed":
            print(json.dumps(task, indent=2))
            result = (task.get("results") or [None])[0] or task.get("result_url")
            if result:
                print(f"RESULT_URL={result}")
            return
        if status == "failed":
            raise SystemExit(f"ERROR: task failed task_id={task_id}: {json.dumps(task)}")
        print(f"STATUS_UPDATE: status={status or 'unknown'} progress={task.get('progress', 0)} attempt={attempt}/{args.max_attempts}")
        time.sleep(args.sleep_seconds)
    raise SystemExit(f"POLL_TIMEOUT: task_id={task_id}")


if __name__ == "__main__":
    sys.exit(main())
