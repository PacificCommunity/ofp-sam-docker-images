#!/bin/sh
# Runs inside the freshly built image before it is pushed. Exit non-zero to stop the push.
set -e
cat > /tmp/fit.R <<'RS'
options(warn = 2) # a version mismatch between TMB, RTMB and Matrix is only a warning
cat(R.version.string, "\n")
for (p in c("TMB", "RTMB", "devtools", "numDeriv", "posterior", "testthat")) {
  library(p, character.only = TRUE, warn.conflicts = FALSE)
  cat(p, as.character(packageVersion(p)), "\n")
}
stopifnot(packageVersion("TMB") >= "1.9.25", packageVersion("RTMB") >= "2.0")

# A normal model: the estimates are the sample mean and the root mean square deviation.
y <- c(1.2, 0.7, 1.9, 1.4, 0.3, 1.1)
model <- function(p) -sum(RTMB::dnorm(y, p$mu, exp(p$log_sd), log = TRUE))
obj <- RTMB::MakeADFun(model, list(mu = 0, log_sd = 0), silent = TRUE)
fit <- nlminb(obj$par, obj$fn, obj$gr)
estimate <- c(fit$par[["mu"]], exp(fit$par[["log_sd"]]))
expected <- c(mean(y), sqrt(mean((y - mean(y))^2)))
cat("mean and sd: estimated", estimate, "expected", expected, "\n")
stopifnot(
  fit$convergence == 0,
  abs(estimate - expected) < 1e-5,
  abs(numDeriv::grad(obj$fn, obj$par) - obj$gr(obj$par)) < 1e-6
)
RS
cd /tmp
# As a user without a home folder, who must be able to use every package.
HOME=/nonexistent setpriv --reuid=65534 --regid=65534 --clear-groups Rscript /tmp/fit.R
echo "image test passed"
