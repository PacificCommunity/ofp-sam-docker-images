FROM rocker/r-ver:4.6.2@sha256:110cf95959f349835d9885b80772332a2bae4512c19afce99828d4a194ebe84c

LABEL org.opencontainers.image.source="https://github.com/PacificCommunity/ofp-sam-docker-images"
LABEL org.opencontainers.image.title="Fisheries workflow"
LABEL org.opencontainers.image.description="R, RTMB and Quarto runtime for the fisheries workflow demonstration"

ENV PYTHONDONTWRITEBYTECODE=1 PYTHONUNBUFFERED=1 \
    MAKEFLAGS=-j2 OPENBLAS_NUM_THREADS=1 OMP_NUM_THREADS=1

RUN apt-get update && apt-get install -y --no-install-recommends \
    python3 python-is-python3 ca-certificates curl build-essential fonts-dejavu-core \
    pkg-config libuv1-dev \
    && rm -rf /var/lib/apt/lists/*

ARG QUARTO_VERSION=1.11.10
ARG QUARTO_SHA256=23e95cb200c729f2b3b73269da21cc6e01e8c267c072bb5a19c1977b87bf591c
RUN curl --fail --location --retry 3 \
    "https://github.com/quarto-dev/quarto-cli/releases/download/v${QUARTO_VERSION}/quarto-${QUARTO_VERSION}-linux-amd64.tar.gz" \
    --output /tmp/quarto.tar.gz \
    && echo "${QUARTO_SHA256}  /tmp/quarto.tar.gz" | sha256sum --check \
    && tar --extract --gzip --file /tmp/quarto.tar.gz --directory /opt \
    && ln -s "/opt/quarto-${QUARTO_VERSION}/bin/quarto" /usr/local/bin/quarto \
    && rm /tmp/quarto.tar.gz

COPY packages.lock.json install-runtime.py check-runtime.py smoke.qmd /opt/fisheries-runtime/
RUN python /opt/fisheries-runtime/install-runtime.py

WORKDIR /workspace
CMD ["python"]
