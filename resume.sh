#!/bin/bash
# ===========================================================
#  Portable-OpenClaude - Resume a previous session (Linux/macOS)
#  Usage:
#    ./resume.sh                 Pick a past session interactively
#    ./resume.sh <session-id>    Resume that specific session
# ===========================================================
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
if [ -z "$1" ]; then
    exec bash "$SCRIPT_DIR/start.sh" --resume
else
    exec bash "$SCRIPT_DIR/start.sh" --resume "$1"
fi
