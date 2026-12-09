# tuna-flow-browser

`tuna-flow` with a headless browser, for R package tests that open HTML pages
in Chrome through Python Playwright.

```bash
docker pull ghcr.io/pacificcommunity/tuna-flow-browser:latest
docker run --rm -it -v "$PWD":/work ghcr.io/pacificcommunity/tuna-flow-browser:latest bash
```

Contents:

- base: `ghcr.io/pacificcommunity/tuna-flow:v2.5`, pinned by digest
  (R 4.6.0, Ubuntu 24.04, Python 3.12.3, MFCL; see `tuna-flow/README.md`)
- Google Chrome stable `159.0.8154.58-1`, checked by sha256, started through
  `/usr/bin/google-chrome` or `/usr/bin/google-chrome-stable`
- `python3-pip` `24.0+dfsg-1ubuntu1.3` and `fonts-liberation` `1:2.1.5-3`
  (apt, pinned)
- Python packages `playwright==1.65.3` and `greenlet==3.5.6` (its only
  dependency) in the system Python (`python3`), installed with `--no-deps`

Playwright drives the system Chrome; no Playwright browser is downloaded:

```python
p.chromium.launch(executable_path="/usr/bin/google-chrome", headless=True, args=["--no-sandbox"])
```

Batch jobs often run as a user whose `HOME` is unset, missing or not
writable, and Chrome then exits at start-up. Both commands above are a
launcher that keeps `HOME` when it is a directory owned by the job's uid and
writable by it; otherwise it makes a new private directory (mode 700) with
`mktemp` in `$TMPDIR`, or in `/tmp` when that fails, and starts Chrome with
it. It never reuses an existing directory and never creates `HOME`; when no
directory can be made it prints one message and exits 1. The directories are
not removed. A `TMPDIR` that is not a writable directory is dropped before
Chrome starts, because Chrome aborts when it cannot use it. Playwright's `channel="chrome"` starts `/opt/google/chrome/chrome`
directly and bypasses the launcher, so use `executable_path` as above.

Google keeps only recent Chrome versions in its download pool. When the pinned
`.deb` is gone the build stops; move `CHROME_VERSION` and `CHROME_SHA256` in
the `Dockerfile` to the current version (from
`https://dl.google.com/linux/chrome/deb/dists/stable/main/binary-amd64/Packages`).
The same holds for the pinned apt packages when Ubuntu replaces a version.

`test.sh` checks that `python3` imports playwright, that both commands run,
and that a headless page loads through the system Chrome as root and as uid
65534 with `HOME=/nonexistent`. It also checks the launcher with `HOME` unset,
with a missing `TMPDIR`, as a uid without a passwd entry (4242), with a
foreign writable `HOME` and a pre-created fallback directory (neither used),
with the uid's own `HOME` (kept), and with nowhere to make a home (exit 1).
