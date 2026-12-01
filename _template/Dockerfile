# Copy this folder to <your-image-name>/ and edit. Everything here becomes public.
# Pin the base image (tag + digest) so rebuilds are reproducible.
FROM rocker/r-ver:4.5.1

LABEL org.opencontainers.image.description="One line: what this image is for"

# System libraries
RUN apt-get update && apt-get install -y --no-install-recommends \
      libcurl4-openssl-dev libssl-dev \
    && rm -rf /var/lib/apt/lists/*

# Public R packages, pinned to a snapshot date for reproducibility
RUN Rscript -e 'options(repos = c(CRAN = "https://packagemanager.posit.co/cran/2025-11-01")); \
                install.packages(c("remotes", "jsonlite"))'

# Private packages: never bake a token in. Use a BuildKit secret, which the
# workflow provides when the Dockerfile mentions id=github_pat:
# RUN --mount=type=secret,id=github_pat \
#     GITHUB_PAT="$(cat /run/secrets/github_pat)" Rscript -e 'remotes::install_github("org/private-pkg")'
# Better: keep private packages out of public images and install them at run time.

WORKDIR /work
CMD ["bash"]
