#!/bin/sh
# Runs inside the freshly built image before it is pushed. Exit non-zero to stop the push.
set -e
python3 -c 'import playwright'
/usr/bin/google-chrome --version
/usr/bin/google-chrome-stable --version
cat > /tmp/browser-check.py <<'EOF'
from playwright.sync_api import sync_playwright
with sync_playwright() as p:
    browser = p.chromium.launch(executable_path="/usr/bin/google-chrome", headless=True, args=["--no-sandbox"])
    page = browser.new_page()
    page.goto("data:text/html,<title>ok</title><p id=x>browser test</p>")
    assert page.title() == "ok", page.title()
    assert page.inner_text("#x") == "browser test"
    print("chrome", browser.version)
    browser.close()
EOF
python3 /tmp/browser-check.py
# Batch jobs run as a user without a writable home; Chrome must start there too.
HOME=/nonexistent setpriv --reuid=65534 --regid=65534 --clear-groups python3 /tmp/browser-check.py
[ ! -e /nonexistent ] || { echo "the launcher created HOME=/nonexistent"; exit 1; }
# Root could create HOME; the launcher must not.
HOME=/nonexistent /usr/bin/google-chrome --version
[ ! -e /nonexistent ] || { echo "the launcher created HOME=/nonexistent as root"; exit 1; }

# Launcher cases. Each starts Chrome through a command name as a given uid and
# loads a page; page_loads fails if Chrome did not start.
cat > /tmp/page-loads.sh <<'EOF'
#!/bin/sh
"$1" --headless --no-sandbox --disable-gpu --dump-dom 'data:text/html,<p>launcher-ok</p>' 2>/dev/null | grep -q launcher-ok
EOF
chmod 755 /tmp/page-loads.sh
as_uid() { u=$1; shift; setpriv --reuid="$u" --regid="$u" --clear-groups "$@"; }
# Private homes made for uid $2 in $1: directories owned by that uid, mode 700.
homes() { find "$1" -mindepth 1 -maxdepth 1 -type d -name 'chrome-home.*' -user "$2" -perm 700 | wc -l; }
fresh_tmp() { d=$(mktemp -d /tmp/launcher-test.XXXXXX); chmod 1777 "$d"; echo "$d"; }

# uid 4242 has no passwd entry.
! getent passwd 4242 >/dev/null || { echo "uid 4242 unexpectedly has a passwd entry"; exit 1; }

# HOME unset, through both command names, for uid 4242 and 65534.
for cmd in /usr/bin/google-chrome /usr/bin/google-chrome-stable; do
  for u in 4242 65534; do
    t=$(fresh_tmp)
    as_uid "$u" env -u HOME TMPDIR="$t" /tmp/page-loads.sh "$cmd"
    [ "$(homes "$t" "$u")" = 1 ] || { echo "HOME unset ($cmd, uid $u): no private home in TMPDIR"; exit 1; }
  done
done

# TMPDIR names a missing directory: the home is made in /tmp.
before=$(homes /tmp 4242)
as_uid 4242 env HOME=/nonexistent TMPDIR=/tmp/no-such-dir /tmp/page-loads.sh /usr/bin/google-chrome
[ "$(homes /tmp 4242)" = $((before + 1)) ] || { echo "TMPDIR missing: no private home in /tmp"; exit 1; }

# A writable directory owned by someone else is not used as HOME, and neither
# is a pre-created fallback path of the kind v1.1 used.
t=$(fresh_tmp)
foreign=$(mktemp -d "$t/foreign.XXXXXX"); chmod 777 "$foreign"
mkdir -m 777 "$t/chrome-home-4242"
as_uid 4242 env HOME="$foreign" TMPDIR="$t" /tmp/page-loads.sh /usr/bin/google-chrome
[ -z "$(ls -A "$foreign")" ] || { echo "Chrome wrote into a foreign HOME"; exit 1; }
[ -z "$(ls -A "$t/chrome-home-4242")" ] || { echo "Chrome used the pre-created chrome-home-4242"; exit 1; }
[ "$(homes "$t" 4242)" = 1 ] || { echo "foreign HOME: no private home made"; exit 1; }

# The uid's own writable HOME is kept.
own=$(fresh_tmp); chown 4242:4242 "$own"; chmod 700 "$own"
t=$(fresh_tmp)
as_uid 4242 env HOME="$own" TMPDIR="$t" /tmp/page-loads.sh /usr/bin/google-chrome
[ "$(homes "$t" 4242)" = 0 ] || { echo "own HOME was replaced"; exit 1; }

# No place for a home: one message and exit 1. /tmp is writable here, so a
# copy of the launcher uses a directory uid 4242 cannot write in its place.
t=$(mktemp -d /tmp/launcher-test.XXXXXX); chmod 755 "$t"
sed 's#/tmp#'"$t"'#g' /usr/local/bin/google-chrome-launcher > /tmp/launcher-ro.sh
chmod 755 /tmp/launcher-ro.sh
set +e
msg=$(as_uid 4242 env HOME=/nonexistent TMPDIR="$t/missing" /tmp/launcher-ro.sh --version 2>&1)
rc=$?
set -e
[ "$rc" = 1 ] || { echo "no home possible: exit $rc, expected 1"; exit 1; }
[ "$(printf '%s\n' "$msg" | wc -l)" = 1 ] || { echo "no home possible: expected one message line, got: $msg"; exit 1; }
case $msg in "google-chrome: HOME (/nonexistent)"*) ;; *) echo "unexpected message: $msg"; exit 1;; esac

Rscript -e 'stopifnot(requireNamespace("jsonlite", quietly = TRUE))'
echo "image test passed"
