#!/usr/bin/env bash
set -euo pipefail

TARGET_DIR="${1:-/opt/flask-student-staging}"
PORT="${2:-5000}"

mkdir -p "$TARGET_DIR"
cp app.py requirements.txt "$TARGET_DIR/"
cp -R templates "$TARGET_DIR/"

if command -v pkill >/dev/null 2>&1; then
    pkill -f "gunicorn.*:${PORT}" || true
fi

# Recreate the deployment environment so a partially deleted or stale venv
# cannot cause a deployment failure on the Jenkins host.
python3 -m venv --clear "$TARGET_DIR/.venv"
VENV_PYTHON="$TARGET_DIR/.venv/bin/python3"
"$VENV_PYTHON" -m pip install --upgrade pip
"$VENV_PYTHON" -m pip install -r "$TARGET_DIR/requirements.txt"

# Prevent Jenkins from terminating the detached staging process when the build
# finishes. JENKINS_NODE_COOKIE is the process-tree marker used by Pipeline.
JENKINS_NODE_COOKIE=dontKillMe nohup "$TARGET_DIR/.venv/bin/gunicorn" \
    --bind "0.0.0.0:${PORT}" \
    --workers 2 \
    --chdir "$TARGET_DIR" \
    app:app > "$TARGET_DIR/staging.log" 2>&1 &

echo "Staging deployment started on port ${PORT}"
