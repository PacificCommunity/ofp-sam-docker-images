# tuna-flow plus a headless browser, for R package tests that open HTML
# pages in Chrome through Playwright (for example kimsa.view's viewer tests).
FROM ghcr.io/pacificcommunity/tuna-flow:v2.5@sha256:c87f1f6d9d4f62dc447844b58afe35f96af175bf933cb6cffbbbe39a59172360

ARG CHROME_VERSION=159.0.8154.58-1
ARG CHROME_SHA256=5ab9d93f3a84a2b1d9b5f40ef0561a5f67a242c073988054654f97ba2fa98e9a
ARG PLAYWRIGHT_VERSION=1.65.3
ARG GREENLET_VERSION=3.5.6

LABEL org.opencontainers.image.description="tuna-flow v2.5 with Google Chrome and Python Playwright for headless browser tests"
LABEL org.pacificcommunity.base="ghcr.io/pacificcommunity/tuna-flow:v2.5"
LABEL org.pacificcommunity.chrome.version="${CHROME_VERSION}"
LABEL org.pacificcommunity.playwright.version="${PLAYWRIGHT_VERSION}"

# Google Chrome stable at a fixed version, checked by sha256. apt resolves its
# library dependencies. Google keeps only recent versions in its pool; when
# this one is gone, move both ARGs to a current version.
RUN set -eux; \
    curl -fsSL --retry 3 -o /tmp/chrome.deb \
      "https://dl.google.com/linux/chrome/deb/pool/main/g/google-chrome-stable/google-chrome-stable_${CHROME_VERSION}_amd64.deb"; \
    echo "${CHROME_SHA256}  /tmp/chrome.deb" | sha256sum -c -; \
    apt-get update; \
    apt-get install -y --no-install-recommends /tmp/chrome.deb python3-pip fonts-liberation; \
    rm -f /tmp/chrome.deb /etc/apt/sources.list.d/google-chrome.list; \
    apt-get clean; rm -rf /var/lib/apt/lists/*; \
    /usr/bin/google-chrome --version

# Python Playwright drives the system Chrome (/usr/bin/google-chrome), so no
# Playwright browser download is needed.
RUN python3 -m pip install --no-cache-dir --break-system-packages \
      "playwright==${PLAYWRIGHT_VERSION}" "greenlet==${GREENLET_VERSION}" && \
    python3 -c "import playwright, greenlet; print('playwright', '${PLAYWRIGHT_VERSION}', 'greenlet', greenlet.__version__)"

# /usr/bin/google-chrome becomes a launcher that falls back to a writable home.
COPY chrome-launcher.sh /usr/local/bin/google-chrome-launcher
RUN ln -sf /usr/local/bin/google-chrome-launcher /usr/bin/google-chrome

ENV PLAYWRIGHT_SKIP_BROWSER_DOWNLOAD=1
