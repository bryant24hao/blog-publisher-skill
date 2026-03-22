#!/usr/bin/env bash
set -euo pipefail

# Publish a file to a GitHub repo via the Contents API.
# Uses `gh` CLI for authentication.
#
# Usage:
#   bash publish.sh --repo OWNER/REPO --path FILE_PATH --content "CONTENT" --message "COMMIT MSG" [--branch BRANCH]

REPO=""
FILE_PATH=""
CONTENT=""
MESSAGE=""
BRANCH="main"

while [[ $# -gt 0 ]]; do
  case "$1" in
    --repo)    REPO="$2"; shift 2 ;;
    --path)    FILE_PATH="$2"; shift 2 ;;
    --content) CONTENT="$2"; shift 2 ;;
    --message) MESSAGE="$2"; shift 2 ;;
    --branch)  BRANCH="$2"; shift 2 ;;
    *) echo "Unknown option: $1" >&2; exit 1 ;;
  esac
done

if [[ -z "$REPO" || -z "$FILE_PATH" || -z "$CONTENT" || -z "$MESSAGE" ]]; then
  echo "Error: --repo, --path, --content, and --message are all required." >&2
  exit 1
fi

# Base64 encode the content
CONTENT_B64=$(printf '%s' "$CONTENT" | base64)

# Check if file already exists (to get SHA for updates)
EXISTING_SHA=""
EXISTING=$(gh api "repos/${REPO}/contents/${FILE_PATH}?ref=${BRANCH}" 2>/dev/null || true)
if [[ -n "$EXISTING" ]]; then
  EXISTING_SHA=$(echo "$EXISTING" | jq -r '.sha // empty')
fi

# Build the JSON payload
if [[ -n "$EXISTING_SHA" ]]; then
  PAYLOAD=$(jq -n \
    --arg message "$MESSAGE" \
    --arg content "$CONTENT_B64" \
    --arg branch "$BRANCH" \
    --arg sha "$EXISTING_SHA" \
    '{message: $message, content: $content, branch: $branch, sha: $sha}')
else
  PAYLOAD=$(jq -n \
    --arg message "$MESSAGE" \
    --arg content "$CONTENT_B64" \
    --arg branch "$BRANCH" \
    '{message: $message, content: $content, branch: $branch}')
fi

# Create or update the file
RESULT=$(gh api "repos/${REPO}/contents/${FILE_PATH}" -X PUT --input - <<< "$PAYLOAD")

COMMIT_SHA=$(echo "$RESULT" | jq -r '.commit.sha // empty')
COMMIT_URL=$(echo "$RESULT" | jq -r '.commit.html_url // empty')

if [[ -n "$COMMIT_SHA" ]]; then
  echo "Published successfully!"
  echo "Commit: ${COMMIT_SHA:0:7}"
  echo "URL: $COMMIT_URL"
  exit 0
else
  echo "Error: Failed to publish." >&2
  echo "$RESULT" >&2
  exit 1
fi
