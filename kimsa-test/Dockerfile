# tuna-flow with the TMB and RTMB versions that KIMSA needs, and the packages
# its tests use. KIMSA itself is private: each job installs it at run time.
FROM ghcr.io/pacificcommunity/tuna-flow:v2.5@sha256:c87f1f6d9d4f62dc447844b58afe35f96af175bf933cb6cffbbbe39a59172360

ARG TMB_VERSION=1.9.25
ARG TMB_SHA256=cf9663b29949cd5eaccb32e11900c9e07caec7d6ac4f17cfd938317dc33acff2
ARG RTMB_VERSION=2.0
ARG RTMB_SHA256=a87b21eb5b30071c702b6b45866dfd2ee2aee51d78da0cbf4fdab5d7c1454635
# Other CRAN packages come from the dated snapshot the base image already uses.
ARG CRAN_SNAPSHOT=https://p3m.dev/cran/__linux__/noble/2026-06-23

LABEL org.opencontainers.image.description="tuna-flow v2.5 with TMB 1.9.25, RTMB 2.0, devtools, numDeriv and posterior"
LABEL org.pacificcommunity.base="ghcr.io/pacificcommunity/tuna-flow:v2.5"

# The base's packages, to show below that only TMB and RTMB changed.
RUN mkdir -p /usr/local/share/kimsa-test && \
    Rscript -e 'ip <- installed.packages()[, c("Package", "Version", "LibPath")]; write.table(ip[order(ip[, 1], ip[, 3]), ], "/usr/local/share/kimsa-test/r-packages-base.tsv", sep = "\t", row.names = FALSE, quote = FALSE)'

RUN Rscript -e "options(repos = c(CRAN = '${CRAN_SNAPSHOT}'), warn = 2); \
  install.packages(setdiff(c('devtools', 'numDeriv', 'posterior'), rownames(installed.packages())))"

# CRAN's archive keeps these addresses for good. RTMB is compiled against the
# headers of the TMB installed just before it.
RUN set -eu; \
    src="$(mktemp -d)"; cd "$src"; \
    archive=https://cloud.r-project.org/src/contrib/Archive; \
    curl -fsSLO --retry 3 "$archive/TMB/TMB_${TMB_VERSION}.tar.gz"; \
    curl -fsSLO --retry 3 "$archive/RTMB/RTMB_${RTMB_VERSION}.tar.gz"; \
    echo "${TMB_SHA256}  TMB_${TMB_VERSION}.tar.gz" | sha256sum -c -; \
    echo "${RTMB_SHA256}  RTMB_${RTMB_VERSION}.tar.gz" | sha256sum -c -; \
    MAKEFLAGS=-j2 R CMD INSTALL "TMB_${TMB_VERSION}.tar.gz"; \
    MAKEFLAGS=-j2 R CMD INSTALL "RTMB_${RTMB_VERSION}.tar.gz"; \
    cd /; rm -rf "$src"

# Stop if another package of the base changed, or if one that compiles against
# the TMB or RTMB headers was left as built with the old ones.
RUN Rscript -e 'before <- read.delim("/usr/local/share/kimsa-test/r-packages-base.tsv", colClasses = "character"); \
  ip <- installed.packages(); \
  now <- as.data.frame(ip[, c("Package", "Version", "LibPath")]); \
  kept <- before[!before$Package %in% c("TMB", "RTMB"), ]; \
  gone <- setdiff(do.call(paste, kept), do.call(paste, now)); \
  if (length(gone)) stop("packages of the base changed: ", paste(gone, collapse = "; ")); \
  links <- strsplit(gsub("\\s|\\([^)]*\\)", "", ip[, "LinkingTo"]), ","); \
  stale <- setdiff(ip[vapply(links, function(x) any(c("TMB", "RTMB") %in% x), NA), "Package"], "RTMB"); \
  if (length(stale)) stop("rebuild against the new TMB: ", paste(stale, collapse = ", "))'
