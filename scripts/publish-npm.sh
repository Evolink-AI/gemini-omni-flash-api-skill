#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
STAGING="${TMPDIR:-/tmp}/evolink-gemini-omni-flash-npm-publish"
DRY_RUN=0
OTP=""

while [ "$#" -gt 0 ]; do
  case "$1" in
    --dry-run)
      DRY_RUN=1
      shift
      ;;
    --otp)
      if [ -z "${2:-}" ]; then
        echo "Missing value for --otp" >&2
        exit 2
      fi
      OTP="$2"
      shift 2
      ;;
    *)
      echo "Unknown argument: $1" >&2
      exit 2
      ;;
  esac
done

rm -rf "$STAGING"
mkdir -p "$STAGING"

rsync -a --delete   --exclude .git   --exclude node_modules   --exclude reports   --exclude '.codex/model-repo-pipeline/runs'   "$ROOT"/ "$STAGING"/

cp "$ROOT/README.npm.md" "$STAGING/README.md"
rm -f "$STAGING"/README.*.md

cd "$STAGING"
npm pack --dry-run --json --ignore-scripts
if [ "$DRY_RUN" -eq 1 ]; then
  exit 0
fi
if [ -n "$OTP" ]; then
  npm publish --access public --auth-type=web --otp "$OTP"
else
  npm publish --access public --auth-type=web
fi
