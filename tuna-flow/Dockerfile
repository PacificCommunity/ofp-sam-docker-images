# syntax=docker/dockerfile:1.7

# 4.6.1 is the last R 4.6 patch release that rocker builds on Ubuntu 24.04
# (noble); 4.6.2 moved to 26.04, with other compilers and system libraries.
FROM rocker/rstudio:4.6.1@sha256:8d262d11e2eb42af560df4ed77293aa57a71290254099602ad6052a05ac30484

# Every CRAN package comes from this dated snapshot, except TMB and RTMB, which
# are compiled from the CRAN source archives below.
ARG CRAN_SNAPSHOT=https://p3m.dev/cran/__linux__/noble/2026-12-22
ARG TMB_VERSION=1.9.27
ARG TMB_SHA256=d7224bfccfa9d7c3ed08ecd34d6ab0b9fcb1c5ca1fc3ee8938bf71943c3615d7
ARG RTMB_VERSION=3.0
ARG RTMB_SHA256=c5ca5a21c715133adba66177faee258c11fea85e327fbc26301e92ea403020b6
ARG QUARTO_VERSION=1.11.10
ARG QUARTO_SHA256=30b1e4bda36aa55571c29c8d325f427d632e3a26108a017832e6a72ffc7b9d37
ARG VIP_COMMIT=c5b90e78c64adc440f6742f69d364c3a711e10e1
ARG MFCL_EXECUTABLE_VERSION=v26-tag-premix-rr-fix
ARG MFCL_EXECUTABLE_FULL_VERSION=2.6.0-tag-premixing-reporting-rate-fix
ARG MFCL_EXECUTABLE_DATE=2026-07-26
ARG MFCL_EXECUTABLE_SHA256=13f5b1b6a8873cfd9afc850b3bdcb46d5bb62d28dcc70604362e4c89b29fb682
ARG MFCL_EXECUTABLE_VARIANT=tag-premixing-reporting-rate-fix
ARG MFCL_EXECUTABLE_SOURCE=PacificCommunity/ofp-sam-mfcl@a5a83cd
ARG MFCL_2023_DIAGNOSTIC_VERSION=2.2.2.0
ARG MFCL_2023_DIAGNOSTIC_SOURCE=PacificCommunity/ofp-sam-bet-2023-diagnostic@81fc412
ARG MFCL_2023_DIAGNOSTIC_SHA256=b872c4d049a305d6d89600aea50ffb5d714ab1e5083c44cc712464612dd66aa2

LABEL org.pacificcommunity.mfcl.executable="mfclo64"
LABEL org.pacificcommunity.mfcl.version="${MFCL_EXECUTABLE_FULL_VERSION}"
LABEL org.pacificcommunity.mfcl.version_code="${MFCL_EXECUTABLE_VERSION}"
LABEL org.pacificcommunity.mfcl.date="${MFCL_EXECUTABLE_DATE}"
LABEL org.pacificcommunity.mfcl.sha256="${MFCL_EXECUTABLE_SHA256}"
LABEL org.pacificcommunity.mfcl.variant="${MFCL_EXECUTABLE_VARIANT}"
LABEL org.pacificcommunity.mfcl.source="${MFCL_EXECUTABLE_SOURCE}"
LABEL org.pacificcommunity.mfcl.2023_diagnostic.version="${MFCL_2023_DIAGNOSTIC_VERSION}"
LABEL org.pacificcommunity.mfcl.2023_diagnostic.source="${MFCL_2023_DIAGNOSTIC_SOURCE}"
LABEL org.pacificcommunity.mfcl.2023_diagnostic.sha256="${MFCL_2023_DIAGNOSTIC_SHA256}"

ENV KFLOW_RUNTIME_UPDATE=off
ENV KFLOW_RUNTIME_UPDATE_INTERVAL_HOURS=24
ENV KFLOW_RUNTIME_QUIET_INSTALL=true
ENV KFLOW_RUNTIME_LIBRARY=/home/rstudio/R/site-library
ENV KFLOW_RUNTIME_REQUIRE_PRIVATE_PACKAGES=false
ENV MFCL_EXECUTABLE=/home/mfcl/mfclo64
ENV MFCL_EXECUTABLE_VERSION=${MFCL_EXECUTABLE_VERSION}
ENV MFCL_EXECUTABLE_FULL_VERSION=${MFCL_EXECUTABLE_FULL_VERSION}
ENV MFCL_EXECUTABLE_DATE=${MFCL_EXECUTABLE_DATE}
ENV MFCL_EXECUTABLE_SHA256=${MFCL_EXECUTABLE_SHA256}
ENV MFCL_EXECUTABLE_VARIANT=${MFCL_EXECUTABLE_VARIANT}
ENV MFCL_EXECUTABLE_SOURCE=${MFCL_EXECUTABLE_SOURCE}
ENV MFCL_2023_DIAGNOSTIC_EXECUTABLE=/home/mfcl/mfclo64_2023_diagnostic_2.2.2.0
ENV MFCL_2023_DIAGNOSTIC_VERSION=${MFCL_2023_DIAGNOSTIC_VERSION}

RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates \
    curl \
    gnupg \
    lsb-release \
    make \
    cmake \
    pkg-config \
    unzip \
    openssh-client \
    optipng \
    pngquant \
    git \
    rsync \
    tar \
    procps \
    bc \
    pandoc \
    imagemagick \
    jpegoptim \
    libcairo2-dev \
    libcurl4-openssl-dev \
    libfontconfig1-dev \
    libfreetype6-dev \
    libfribidi-dev \
    libgdal-dev \
    libgeos-dev \
    libgit2-dev \
    libharfbuzz-dev \
    libjpeg-dev \
    libpng-dev \
    libproj-dev \
    libssh2-1-dev \
    libssl-dev \
    libtiff5-dev \
    libudunits2-dev \
    libuv1-dev \
    libwebp-dev \
    libxml2-dev \
    webp \
    zlib1g-dev \
    lmodern \
    texlive-xetex \
    texlive-latex-extra \
    texlive-fonts-recommended \
    texlive-plain-generic \
    && apt-get clean && rm -rf /var/lib/apt/lists/*

RUN kpsewhich soul.sty >/dev/null && \
    kpsewhich tocloft.sty >/dev/null && \
    kpsewhich lmodern.sty >/dev/null

RUN set -eux; \
    for url in \
      https://ctan.math.illinois.edu/fonts/fontawesome5.zip \
      https://ctan.math.utah.edu/ctan/tex-archive/fonts/fontawesome5.zip \
      https://mirrors.rit.edu/CTAN/fonts/fontawesome5.zip \
      https://mirrors.ctan.org/fonts/fontawesome5.zip; do \
      curl -fsSL --connect-timeout 15 --max-time 60 --retry 2 --retry-delay 2 \
        "$url" -o /tmp/fontawesome5.zip && break; \
      rm -f /tmp/fontawesome5.zip; \
    done; \
    test -s /tmp/fontawesome5.zip && \
    unzip -q /tmp/fontawesome5.zip -d /tmp && \
    install -d \
      /usr/local/share/texmf/tex/latex/fontawesome5 \
      /usr/local/share/texmf/fonts/type1/public/fontawesome5 \
      /usr/local/share/texmf/fonts/tfm/public/fontawesome5 \
      /usr/local/share/texmf/fonts/opentype/public/fontawesome5 \
      /usr/local/share/texmf/fonts/enc/dvips/fontawesome5 \
      /usr/local/share/texmf/fonts/map/dvips/fontawesome5 && \
    cp -a /tmp/fontawesome5/tex/. /usr/local/share/texmf/tex/latex/fontawesome5/ && \
    cp -a /tmp/fontawesome5/type1/. /usr/local/share/texmf/fonts/type1/public/fontawesome5/ && \
    cp -a /tmp/fontawesome5/tfm/. /usr/local/share/texmf/fonts/tfm/public/fontawesome5/ && \
    cp -a /tmp/fontawesome5/opentype/. /usr/local/share/texmf/fonts/opentype/public/fontawesome5/ && \
    cp -a /tmp/fontawesome5/enc/. /usr/local/share/texmf/fonts/enc/dvips/fontawesome5/ && \
    cp -a /tmp/fontawesome5/map/. /usr/local/share/texmf/fonts/map/dvips/fontawesome5/ && \
    rm -rf /tmp/fontawesome5 /tmp/fontawesome5.zip && \
    mktexlsr && \
    updmap-sys --enable Map=fontawesome5.map && \
    kpsewhich fontawesome5.sty >/dev/null

RUN curl -fL --retry 3 \
    "https://github.com/quarto-dev/quarto-cli/releases/download/v${QUARTO_VERSION}/quarto-${QUARTO_VERSION}-linux-amd64.deb" \
    -o /tmp/quarto.deb && \
    echo "${QUARTO_SHA256}  /tmp/quarto.deb" | sha256sum -c - && \
    apt-get update && apt-get install -y /tmp/quarto.deb && \
    rm -f /tmp/quarto.deb && \
    apt-get clean && rm -rf /var/lib/apt/lists/*

# Make the snapshot the default repository, also for packages that a job installs
# at run time, and bring the packages that come with R up to it before anything
# is compiled against them.
ENV CRAN=${CRAN_SNAPSHOT}
RUN echo "options(repos = c(CRAN = '${CRAN_SNAPSHOT}'))" >> "$(R RHOME)/etc/Rprofile.site" && \
    Rscript -e "options(warn = 2); update.packages(ask = FALSE)"

RUN Rscript -e "options(warn = 2); install.packages(c( \
  'Rcpp','cpp11','cli','glue','rlang','lifecycle','vctrs','withr', \
  'jsonlite','curl','openssl','sys','processx','callr','desc','pkgload', \
  'fs','cachem','memoise','mime','base64enc','digest','fastmap', \
  'yaml','evaluate','xfun','highr','knitr','htmltools','jquerylib', \
  'fontawesome','later','promises','httpuv','htmlwidgets','purrr','tibble' \
))"

RUN Rscript -e "options(warn = 2); install.packages('RcppEigen')"

# CRAN moves a source archive to Archive/ when a newer version replaces it.
# RTMB is compiled against the headers of the TMB installed just before it.
RUN set -eu; \
    src="$(mktemp -d)"; cd "$src"; \
    cran=https://cloud.r-project.org/src/contrib; \
    for package in "TMB ${TMB_VERSION} ${TMB_SHA256}" "RTMB ${RTMB_VERSION} ${RTMB_SHA256}"; do \
      set -- $package; archive="$1_$2.tar.gz"; \
      curl -fsSLO --retry 3 "$cran/$archive" || curl -fsSLO --retry 3 "$cran/Archive/$1/$archive"; \
      echo "$3  $archive" | sha256sum -c -; \
      MAKEFLAGS=-j2 R CMD INSTALL "$archive"; \
    done; \
    cd /; rm -rf "$src"

RUN Rscript -e "options(warn = 2); install.packages('shiny')"

RUN Rscript -e "options(warn = 2); install.packages(c( \
  'shinyjs','shinydashboard','shinyWidgets','shinyFiles', \
  'DT','plotly','future','rstudioapi','stringr','scales','MASS', \
  'ggplot2','cowplot','dplyr','tidyr','viridis','patchwork','reshape2', \
  'rmdformats','kableExtra','GGally','tidyverse','data.table','here', \
  'remotes','iterators','maps', \
  'rpart.plot','partykit','broom','yardstick','sf', \
  'devtools','numDeriv','posterior' \
))"

# vip 0.4.6 is temporarily unavailable from CRAN for R 4.6. Install the
# matching upstream release commit explicitly to keep its existing API stable.
RUN Rscript -e "options(warn = 2); install.packages('foreach'); \
if (!requireNamespace('foreach', quietly = TRUE)) stop('foreach installation failed', call. = FALSE)"

RUN Rscript -e "remotes::install_github( \
  paste0('koalaverse/vip@', '${VIP_COMMIT}'), \
  dependencies = FALSE, upgrade = 'never' \
); if (!requireNamespace('vip', quietly = TRUE)) stop('vip installation failed', call. = FALSE); \
if (as.character(utils::packageVersion('vip')) != '0.4.6') stop('Unexpected vip version: ', utils::packageVersion('vip'), call. = FALSE)"

RUN Rscript -e "install.packages( \
  'FLCore', \
  repos = c('https://flr.r-universe.dev', getOption('repos')) \
)"

RUN Rscript -e "remotes::install_github('PacificCommunity/ofp-sam-flr4mfcl', upgrade = 'never')"
RUN Rscript -e "remotes::install_github('PacificCommunity/ofp-sam-CondorBox', upgrade = 'never')"
RUN Rscript -e "remotes::install_github('PacificCommunity/tandoori', upgrade = 'never')"

RUN Rscript -e "required <- c( \
  'fs','sass','bslib','rmarkdown','shiny','htmlwidgets', \
  'shinyjs','shinydashboard','shinyWidgets','shinyFiles', \
  'DT','plotly','rmdformats','kableExtra','tidyverse', \
  'jsonlite','curl','yaml','remotes','data.table','ggplot2','dplyr','tidyr', \
  'rpart.plot','partykit','vip','broom','yardstick','sf','maps', \
  'RcppEigen','TMB','RTMB','devtools','numDeriv','posterior' \
); missing <- setdiff(required, rownames(installed.packages())); if (length(missing)) stop('Missing required R packages: ', paste(missing, collapse = ', '), call. = FALSE)"

# The installed version of every R package, with the commit of those from GitHub
# or r-universe.
RUN mkdir -p /usr/local/share/tuna-flow && \
    Rscript -e 'ip <- installed.packages(fields = "RemoteSha")[, c("Package", "Version", "LibPath", "RemoteSha")]; write.table(ip[order(ip[, 1], ip[, 3]), ], "/usr/local/share/tuna-flow/r-packages.tsv", sep = "\t", row.names = FALSE, quote = FALSE)'

COPY scripts/update-kflow-runtime-packages.R /usr/local/bin/update-kflow-runtime-packages.R
COPY scripts/30-update-kflow-runtime-packages /usr/local/bin/30-update-kflow-runtime-packages
COPY scripts/docker-entrypoint.sh /usr/local/bin/docker-entrypoint.sh

RUN chmod -R 777 /var/lib/rstudio-server && \
    chmod -R 777 /home/rstudio

RUN mkdir -p /home/mfcl

COPY mfclo64 /home/mfcl/mfclo64
COPY mfclo64.version /home/mfcl/mfclo64.version
COPY mfclo64_2023_diagnostic_2.2.2.0 /home/mfcl/mfclo64_2023_diagnostic_2.2.2.0
COPY mfclo64_2023_diagnostic_2.2.2.0.version /home/mfcl/mfclo64_2023_diagnostic_2.2.2.0.version

RUN chmod 0755 /home/mfcl/mfclo64 \
      /home/mfcl/mfclo64_2023_diagnostic_2.2.2.0 \
      /usr/local/bin/30-update-kflow-runtime-packages \
      /usr/local/bin/docker-entrypoint.sh && \
    echo "${MFCL_EXECUTABLE_SHA256}  /home/mfcl/mfclo64" | sha256sum -c - && \
    echo "${MFCL_2023_DIAGNOSTIC_SHA256}  /home/mfcl/mfclo64_2023_diagnostic_2.2.2.0" | sha256sum -c -

RUN ln -sf /home/mfcl/mfclo64 /home/mfcl/mfclo64_2026 && \
    ln -sf /home/mfcl/mfclo64 /home/mfcl/mfclo64_2026_07_26_v26_tag_premix_rr_fix && \
    ln -sf /home/mfcl/mfclo64_2023_diagnostic_2.2.2.0 /home/mfcl/mfclo64_2023_diagnostic

RUN echo "copilot-enabled=1" >> /etc/rstudio/rsession.conf

EXPOSE 3838 3839

ENTRYPOINT ["/usr/local/bin/docker-entrypoint.sh"]
CMD ["/init"]
