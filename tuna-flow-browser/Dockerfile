# tuna-flow plus a headless browser, for R package tests that open HTML
# pages in Chrome through Playwright.
FROM ghcr.io/pacificcommunity/tuna-flow:v2.5@sha256:c87f1f6d9d4f62dc447844b58afe35f96af175bf933cb6cffbbbe39a59172360

ARG CHROME_VERSION=159.0.8154.58-1
ARG CHROME_SHA256=5ab9d93f3a84a2b1d9b5f40ef0561a5f67a242c073988054654f97ba2fa98e9a
ARG PLAYWRIGHT_VERSION=1.65.3
ARG GREENLET_VERSION=3.5.6
ARG PYTHON3_PIP_VERSION=24.0+dfsg-1ubuntu1.3
ARG FONTS_LIBERATION_VERSION=1:2.1.5-3

LABEL org.opencontainers.image.description="tuna-flow v2.5 with Google Chrome and Python Playwright for headless browser tests"
LABEL org.pacificcommunity.base="ghcr.io/pacificcommunity/tuna-flow:v2.5"
LABEL org.pacificcommunity.chrome.version="${CHROME_VERSION}"
LABEL org.pacificcommunity.playwright.version="${PLAYWRIGHT_VERSION}"

# Google Chrome stable at a fixed version, checked by sha256. apt resolves its
# library dependencies. Google keeps only recent versions in its pool; when
# this one is gone, move both ARGs to a current version. python3-pip and
# fonts-liberation are pinned to the Ubuntu 24.04 versions; when the archive
# drops one, move its ARG to the current version.
RUN set -eux; \
    curl -fsSL --retry 3 -o /tmp/chrome.deb \
      "https://dl.google.com/linux/chrome/deb/pool/main/g/google-chrome-stable/google-chrome-stable_${CHROME_VERSION}_amd64.deb"; \
    echo "${CHROME_SHA256}  /tmp/chrome.deb" | sha256sum -c -; \
    apt-get update; \
    apt-get install -y --no-install-recommends /tmp/chrome.deb \
      "python3-pip=${PYTHON3_PIP_VERSION}" "fonts-liberation=${FONTS_LIBERATION_VERSION}"; \
    rm -f /tmp/chrome.deb /etc/apt/sources.list.d/google-chrome.list; \
    apt-get clean; rm -rf /var/lib/apt/lists/*; \
    /usr/bin/google-chrome --version

# Python Playwright drives the system Chrome (/usr/bin/google-chrome), so no
# Playwright browser download is needed. playwright 1.65.3 depends only on
# greenlet (pyee is no longer a dependency); --no-deps keeps pip from adding
# anything unpinned, and pip check fails the build if a dependency is missing.
RUN python3 -m pip install --no-cache-dir --break-system-packages --no-deps \
      "playwright==${PLAYWRIGHT_VERSION}" "greenlet==${GREENLET_VERSION}" && \
    python3 -c "import playwright, greenlet; print('playwright', '${PLAYWRIGHT_VERSION}', 'greenlet', greenlet.__version__)" && \
    python3 -m pip show playwright | grep -qx 'Requires: greenlet' && \
    python3 -m pip check

# /usr/bin/google-chrome and /usr/bin/google-chrome-stable become a launcher
# that gives Chrome a private home when the job's home is unusable.
# /opt/google/chrome/chrome (Playwright's channel="chrome") bypasses it.
COPY chrome-launcher.sh /usr/local/bin/google-chrome-launcher
RUN chmod 755 /usr/local/bin/google-chrome-launcher && \
    ln -sf /usr/local/bin/google-chrome-launcher /usr/bin/google-chrome && \
    ln -sf /usr/local/bin/google-chrome-launcher /usr/bin/google-chrome-stable

ENV PLAYWRIGHT_SKIP_BROWSER_DOWNLOAD=1
