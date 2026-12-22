#!/usr/bin/env bash
set -euo pipefail

TARGET_DIR="${1:-/opt/flask-student-staging}"
PORT="${2:-5000}"

mkdir -p "$TARGET_DIR"
cp app.py requirements.txt "$TARGET_DIR/"
cp -R templates "$TARGET_DIR/"

python -m venv "$TARGET_DIR/.venv"
"$TARGET_DIR/.venv/bin/python" -m pip install --upgrade pip
"$TARGET_DIR/.venv/bin/pip" install -r "$TARGET_DIR/requirements.txt"

if command -v pkill >/dev/null 2>&1; then
    pkill -f "gunicorn.*:${PORT}" || true
fi

nohup "$TARGET_DIR/.venv/bin/gunicorn" \
    --bind "0.0.0.0:${PORT}" \
    --workers 2 \
    --chdir "$TARGET_DIR" \
    app:app > "$TARGET_DIR/staging.log" 2>&1 &

echo "Staging deployment started on port ${PORT}"
