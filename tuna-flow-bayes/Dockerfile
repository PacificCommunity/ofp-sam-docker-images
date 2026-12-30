# tuna-flow plus the R packages for Bayesian sampling of RTMB models, so that
# package tests and runs that sample are not skipped for want of them.
FROM ghcr.io/pacificcommunity/tuna-flow:v2.7@sha256:72cc46a2107e3068398d8c0845f563a1fb4914e632ef7397b44f56baadb10453

# CRAN packages come from the dated snapshot the base image already uses.
ARG CRAN_SNAPSHOT=https://p3m.dev/cran/__linux__/noble/2026-12-22
ARG STANESTIMATORS_COMMIT=7d03a631a4c606503bd9e7753864a31f4b1b7f07
ARG SPARSENUTS_COMMIT=2f3f1626219afce68fa2da0d884d4f2dca138117
ARG R4MFCL_COMMIT=fc7ccd477c326c7a2608dd98af72008c6383240e

LABEL org.opencontainers.image.description="tuna-flow v2.7 with SparseNUTS, StanEstimators, rstan, tmbstan and posterior"
LABEL org.pacificcommunity.base="ghcr.io/pacificcommunity/tuna-flow:v2.7"
LABEL org.pacificcommunity.sparsenuts.commit="${SPARSENUTS_COMMIT}"
LABEL org.pacificcommunity.stanestimators.commit="${STANESTIMATORS_COMMIT}"

# The base's packages, to show below that none of them changed.
RUN mkdir -p /usr/local/share/tuna-flow-bayes && \
    Rscript -e 'ip <- installed.packages()[, c("Package", "Version", "LibPath")]; write.table(ip[order(ip[, 1], ip[, 3]), ], "/usr/local/share/tuna-flow-bayes/r-packages-base.tsv", sep = "\t", row.names = FALSE, quote = FALSE)'

RUN Rscript -e "options(repos = c(CRAN = '${CRAN_SNAPSHOT}'), warn = 2); \
  wanted <- c('posterior', 'rstan', 'tmbstan', 'numDeriv', 'loo', 'mvtnorm', 'ellipse', 'microbenchmark', 'sparseinv'); \
  install.packages(setdiff(wanted, rownames(installed.packages())))"

# StanEstimators holds a Stan Math that does not compile with Eigen 5, the RcppEigen of the
# base (its issue 35). It alone is compiled with the headers of the last RcppEigen before
# that, in a library made for it, which then holds all but those headers over to the
# site's: no package uses them at run time. (The library installed into is searched first.)
RUN set -eu; mkdir /tmp/eigen3; cd /tmp/eigen3; \
  curl -fsSLO https://cran.r-project.org/src/contrib/Archive/RcppEigen/RcppEigen_0.3.4.0.2.tar.gz; \
  echo "ecad7ba2129fd48b7ebb825558d38492ed1f3a8934959e27fcd6688175e542bb  RcppEigen_0.3.4.0.2.tar.gz" | sha256sum -c -; \
  mkdir library; R CMD INSTALL --no-docs --library=library RcppEigen_0.3.4.0.2.tar.gz; \
  R_LIBS=/tmp/eigen3/library Rscript -e "options(repos = c(CRAN = '${CRAN_SNAPSHOT}'), warn = 1); \
    remotes::install_github('andrjohns/StanEstimators@${STANESTIMATORS_COMMIT}', lib = '/tmp/eigen3/library', \
                            dependencies = NA, upgrade = 'never', build_vignettes = FALSE)"; \
  rm -r library/RcppEigen; cp -r library/. /usr/local/lib/R/site-library/; \
  cd /; rm -r /tmp/eigen3; Rscript -e "library(StanEstimators)"

# Not on CRAN: each at a fixed commit, its dependencies from above.
RUN Rscript -e "options(repos = c(CRAN = '${CRAN_SNAPSHOT}'), warn = 1); \
  for (package in c('noaa-afsc/SparseNUTS@${SPARSENUTS_COMMIT}', \
                    'PacificCommunity/ofp-sam-R4MFCL@${R4MFCL_COMMIT}')) \
    remotes::install_github(package, dependencies = NA, upgrade = 'never', build_vignettes = FALSE); \
  missing <- setdiff(c('StanEstimators', 'SparseNUTS', 'R4MFCL'), rownames(installed.packages())); \
  if (length(missing)) stop('not installed: ', paste(missing, collapse = ', '))"

RUN Rscript -e 'before <- read.delim("/usr/local/share/tuna-flow-bayes/r-packages-base.tsv", colClasses = "character"); \
  now <- as.data.frame(installed.packages()[, c("Package", "Version", "LibPath")]); \
  gone <- setdiff(do.call(paste, before), do.call(paste, now)); \
  if (length(gone)) stop("packages of the base changed: ", paste(gone, collapse = "; "))'
