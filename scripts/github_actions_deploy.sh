#!/usr/bin/env bash
set -euo pipefail

: "${DEPLOY_KEY:?DEPLOY_KEY is required}"
: "${DEPLOY_HOST:?DEPLOY_HOST is required}"
: "${DEPLOY_USER:?DEPLOY_USER is required}"
: "${DEPLOY_PATH:?DEPLOY_PATH is required}"
: "${ARTIFACT:?ARTIFACT is required}"

KEY_FILE="$(mktemp)"
KNOWN_HOSTS_FILE="$(mktemp)"
trap 'rm -f "$KEY_FILE" "$KNOWN_HOSTS_FILE"' EXIT

printf '%s\n' "$DEPLOY_KEY" > "$KEY_FILE"
chmod 600 "$KEY_FILE"
ssh-keyscan -H "$DEPLOY_HOST" > "$KNOWN_HOSTS_FILE" 2>/dev/null

REMOTE_ARTIFACT="/tmp/$(basename "$ARTIFACT")"
SSH_OPTIONS=(-i "$KEY_FILE" -o "UserKnownHostsFile=$KNOWN_HOSTS_FILE" -o StrictHostKeyChecking=yes)

scp "${SSH_OPTIONS[@]}" "$ARTIFACT" "$DEPLOY_USER@$DEPLOY_HOST:$REMOTE_ARTIFACT"
ssh "${SSH_OPTIONS[@]}" "$DEPLOY_USER@$DEPLOY_HOST" \
    "mkdir -p '$DEPLOY_PATH' && tar -xzf '$REMOTE_ARTIFACT' -C '$DEPLOY_PATH' && rm -f '$REMOTE_ARTIFACT'"

echo "Deployed $ARTIFACT to $DEPLOY_USER@$DEPLOY_HOST:$DEPLOY_PATH"
