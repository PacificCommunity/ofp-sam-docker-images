#!/bin/sh
# Starts Google Chrome with a usable home. Batch jobs (HTCondor and others)
# often run as a user whose HOME is unset or cannot be written, and Chrome
# then exits at start-up (its crash handler finds no profile folder).
#
# HOME is kept when it is a directory owned by this uid and writable by it.
# Otherwise a new private directory (mode 700) is made with mktemp in
# $TMPDIR, or in /tmp when that fails. An existing directory is never reused,
# and HOME itself is never created. The new directory is not removed.
# A TMPDIR that is not a writable directory is dropped: Chrome aborts when it
# cannot make its socket directory there, and uses /tmp without TMPDIR.
uid=$(id -u)

if [ -n "${TMPDIR:-}" ] && ! { [ -d "$TMPDIR" ] && [ -w "$TMPDIR" ]; }; then
  unset TMPDIR
fi

home_ok() {
  [ -n "${HOME:-}" ] && [ -d "$HOME" ] && [ -w "$HOME" ] || return 1
  # Numeric owner of the directory; the trailing slash follows a symlink.
  set -- $(ls -ldn -- "$HOME/" 2>/dev/null)
  [ "${3:-}" = "$uid" ]
}

if ! home_ok; then
  new_home=
  for parent in "${TMPDIR:-}" /tmp; do
    [ -n "$parent" ] || continue
    if new_home=$(mktemp -d "$parent/chrome-home.XXXXXXXX" 2>/dev/null); then
      break
    fi
    new_home=
  done
  if [ -z "$new_home" ]; then
    echo "google-chrome: HOME (${HOME:-unset}) is not a writable directory owned by uid $uid, and no private home could be made in ${TMPDIR:+$TMPDIR or }/tmp" >&2
    exit 1
  fi
  HOME=$new_home
  export HOME
fi
exec /opt/google/chrome/google-chrome "$@"
