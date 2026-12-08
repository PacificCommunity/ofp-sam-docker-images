#!/bin/sh
# Runs inside the freshly built image before it is pushed. Exit non-zero to stop the push.
set -e
python3 -c 'import playwright'
/usr/bin/google-chrome --version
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
Rscript -e 'stopifnot(requireNamespace("jsonlite", quietly = TRUE))'
echo "image test passed"
