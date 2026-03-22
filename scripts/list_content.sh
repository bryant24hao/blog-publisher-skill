#!/usr/bin/env bash
set -euo pipefail

# List existing content files in the blog repo.
#
# Usage:
#   bash list_content.sh --repo OWNER/REPO --type thoughts|posts --locale zh|en [--branch BRANCH]

REPO=""
TYPE=""
LOCALE=""
BRANCH="main"

while [[ $# -gt 0 ]]; do
  case "$1" in
    --repo)    REPO="$2"; shift 2 ;;
    --type)    TYPE="$2"; shift 2 ;;
    --locale)  LOCALE="$2"; shift 2 ;;
    --branch)  BRANCH="$2"; shift 2 ;;
    *) echo "Unknown option: $1" >&2; exit 1 ;;
  esac
done

if [[ -z "$REPO" || -z "$TYPE" || -z "$LOCALE" ]]; then
  echo "Error: --repo, --type, and --locale are all required." >&2
  exit 1
fi

DIR_PATH="content/${LOCALE}/${TYPE}"

RESULT=$(gh api "repos/${REPO}/contents/${DIR_PATH}?ref=${BRANCH}" 2>/dev/null || echo "[]")

echo "$RESULT" | jq -r '.[]? | .name' 2>/dev/null | sort -r
