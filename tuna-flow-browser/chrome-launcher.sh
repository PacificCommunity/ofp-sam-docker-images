#!/bin/sh
# Starts Google Chrome with a writable home. Batch jobs (HTCondor and others)
# often run as a user whose HOME is unset or cannot be written, and Chrome
# then exits at start-up (its crash handler finds no profile folder).
if [ -z "${HOME:-}" ] || ! { mkdir -p "$HOME" 2>/dev/null && [ -w "$HOME" ]; }; then
  HOME="${TMPDIR:-/tmp}/chrome-home-$(id -u)"
  mkdir -p "$HOME"
  export HOME
fi
exec /opt/google/chrome/google-chrome "$@"
