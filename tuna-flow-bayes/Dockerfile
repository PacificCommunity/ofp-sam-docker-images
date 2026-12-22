# tuna-flow plus the R packages for Bayesian sampling of RTMB models, so that
# package tests and runs that sample are not skipped for want of them.
FROM ghcr.io/pacificcommunity/tuna-flow:v2.5@sha256:c87f1f6d9d4f62dc447844b58afe35f96af175bf933cb6cffbbbe39a59172360

# CRAN packages come from the dated snapshot the base image already uses.
ARG CRAN_SNAPSHOT=https://p3m.dev/cran/__linux__/noble/2026-06-23
ARG STANESTIMATORS_COMMIT=d19186c7079c6a08160bb77db5b577a203254bf1
ARG SPARSENUTS_COMMIT=2f3f1626219afce68fa2da0d884d4f2dca138117
ARG R4MFCL_COMMIT=fc7ccd477c326c7a2608dd98af72008c6383240e

LABEL org.opencontainers.image.description="tuna-flow v2.5 with SparseNUTS, StanEstimators, rstan, tmbstan and posterior"
LABEL org.pacificcommunity.base="ghcr.io/pacificcommunity/tuna-flow:v2.5"
LABEL org.pacificcommunity.sparsenuts.commit="${SPARSENUTS_COMMIT}"
LABEL org.pacificcommunity.stanestimators.commit="${STANESTIMATORS_COMMIT}"

# The base's packages, to show below that none of them changed.
RUN mkdir -p /usr/local/share/tuna-flow-bayes && \
    Rscript -e 'ip <- installed.packages()[, c("Package", "Version", "LibPath")]; write.table(ip[order(ip[, 1], ip[, 3]), ], "/usr/local/share/tuna-flow-bayes/r-packages-base.tsv", sep = "\t", row.names = FALSE, quote = FALSE)'

RUN Rscript -e "options(repos = c(CRAN = '${CRAN_SNAPSHOT}'), warn = 2); \
  wanted <- c('posterior', 'rstan', 'tmbstan', 'numDeriv', 'loo', 'mvtnorm', 'ellipse', 'microbenchmark', 'sparseinv'); \
  install.packages(setdiff(wanted, rownames(installed.packages())))"

# Not on CRAN: each at a fixed commit, its dependencies from above.
RUN Rscript -e "options(repos = c(CRAN = '${CRAN_SNAPSHOT}'), warn = 1); \
  for (package in c('andrjohns/StanEstimators@${STANESTIMATORS_COMMIT}', \
                    'noaa-afsc/SparseNUTS@${SPARSENUTS_COMMIT}', \
                    'PacificCommunity/ofp-sam-R4MFCL@${R4MFCL_COMMIT}')) \
    remotes::install_github(package, dependencies = NA, upgrade = 'never', build_vignettes = FALSE); \
  missing <- setdiff(c('StanEstimators', 'SparseNUTS', 'R4MFCL'), rownames(installed.packages())); \
  if (length(missing)) stop('not installed: ', paste(missing, collapse = ', '))"

RUN Rscript -e 'before <- read.delim("/usr/local/share/tuna-flow-bayes/r-packages-base.tsv", colClasses = "character"); \
  now <- as.data.frame(installed.packages()[, c("Package", "Version", "LibPath")]); \
  gone <- setdiff(do.call(paste, before), do.call(paste, now)); \
  if (length(gone)) stop("packages of the base changed: ", paste(gone, collapse = "; "))'
