# tuna-flow-browser

`tuna-flow` with a headless browser, for R package tests that open HTML pages
in Chrome through Python Playwright (for example the viewer tests of
kimsa.view, which skip without one).

```bash
docker pull ghcr.io/pacificcommunity/tuna-flow-browser:latest
docker run --rm -it -v "$PWD":/work ghcr.io/pacificcommunity/tuna-flow-browser:latest bash
```

Contents:

- base: `ghcr.io/pacificcommunity/tuna-flow:v2.5`, pinned by digest
  (R 4.6.0, Ubuntu 24.04, Python 3.12.3, MFCL; see `tuna-flow/README.md`)
- Google Chrome stable `159.0.8154.58-1` at `/usr/bin/google-chrome`,
  checked by sha256
- Python packages `playwright==1.65.3` and `greenlet==3.5.6` in the system
  Python (`python3`)

Playwright drives the system Chrome; no Playwright browser is downloaded:

```python
p.chromium.launch(executable_path="/usr/bin/google-chrome", headless=True, args=["--no-sandbox"])
```

Google keeps only recent Chrome versions in its download pool. When the pinned
`.deb` is gone the build stops; move `CHROME_VERSION` and `CHROME_SHA256` in
the `Dockerfile` to the current version (from
`https://dl.google.com/linux/chrome/deb/dists/stable/main/binary-amd64/Packages`).

`test.sh` checks that `python3` imports playwright, that `google-chrome
--version` runs, and that a headless page loads through the system Chrome.
