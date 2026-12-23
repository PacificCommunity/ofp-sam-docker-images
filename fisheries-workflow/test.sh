#!/bin/sh
# Runs inside the freshly built image before it is pushed. Exit non-zero to stop the push.
# As the workflow's jobs do: a user with no home folder, temporary HOME and XDG folders.
# Checks the pinned versions, a random-effects RTMB fit with warnings as errors, and the
# HTML and Typst PDF renders the reports use.
set -eu
work=$(mktemp -d)
cp /opt/fisheries-runtime/smoke.qmd "$work/"
cat > "$work/fit.R" <<'RS'
options(warn = 2) # a version mismatch between TMB, RTMB and Matrix is only a warning
library(RTMB)
# Gaussian random intercepts: the Laplace approximation is exact, so the fit must
# match the closed-form maximum of the marginal likelihood.
set.seed(1)
groups <- 8; n <- 5
u <- rnorm(groups, 0, 0.7)
y <- rep(u, each = n) + rnorm(groups * n, 2, 0.4)
g <- rep(seq_len(groups), each = n)
model <- function(p) {
  -sum(dnorm(p$u, 0, exp(p$log_tau), log = TRUE)) -
    sum(dnorm(y, p$mu + p$u[g], exp(p$log_sd), log = TRUE))
}
obj <- MakeADFun(model, list(mu = 0, log_sd = 0, log_tau = 0, u = numeric(groups)),
                 random = "u", silent = TRUE)
fit <- nlminb(obj$par, obj$fn, obj$gr)
stopifnot(fit$convergence == 0, abs(fit$par[["mu"]] - mean(y)) < 1e-6)
cat("RTMB Laplace fit checked\n")
RS
chown -R 65534:65534 "$work"
cd "$work"
as_job() {
  HOME="$work/home" XDG_CACHE_HOME="$work/cache" XDG_DATA_HOME="$work/data" XDG_CONFIG_HOME="$work/config" \
    setpriv --reuid=65534 --regid=65534 --clear-groups "$@"
}
as_job python3 /opt/fisheries-runtime/check-runtime.py /opt/fisheries-runtime/packages.lock.json
as_job Rscript --vanilla fit.R
as_job quarto render smoke.qmd --to html --quiet
grep -q "RTMB fit checked" smoke.html
as_job quarto render smoke.qmd --to typst --output smoke.pdf --quiet
head -c 5 smoke.pdf | grep -q "%PDF-"
as_job python3 -c "import sqlite3; sqlite3.connect(':memory:').execute('select 1')"
echo "image test passed"
