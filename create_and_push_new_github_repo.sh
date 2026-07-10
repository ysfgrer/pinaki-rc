#!/usr/bin/env bash
set -euo pipefail

REPO_NAME="${1:-pinaki-rc}"
REMOTE_URL="${2:-}"

git config http.version HTTP/1.1
git config http.postBuffer 524288000
git config http.lowSpeedLimit 0
git config http.lowSpeedTime 999999

if [[ -z "$REMOTE_URL" ]]; then
  if command -v gh >/dev/null 2>&1; then
    gh repo create "ysfgrer/$REPO_NAME" --public --source=. --remote=origin --push
    echo "Created and pushed https://github.com/ysfgrer/$REPO_NAME"
    exit 0
  fi

  cat >&2 <<MSG
GitHub CLI is not installed.

Create an empty GitHub repo first, then run:

  ./create_and_push_new_github_repo.sh $REPO_NAME https://github.com/ysfgrer/$REPO_NAME.git

MSG
  exit 1
fi

if git remote get-url origin >/dev/null 2>&1; then
  git remote set-url origin "$REMOTE_URL"
else
  git remote add origin "$REMOTE_URL"
fi

for attempt in 1 2 3; do
  echo "Push attempt $attempt/3..."
  if git push -u origin main; then
    echo "Pushed Pinaki to $REMOTE_URL"
    exit 0
  fi
  sleep 2
done

cat >&2 <<'MSG'
Push failed.
If HTTPS fails, create/add your SSH key in GitHub and use:

  ./create_and_push_new_github_repo.sh pinaki-rc git@github.com:ysfgrer/pinaki-rc.git

MSG
exit 1
