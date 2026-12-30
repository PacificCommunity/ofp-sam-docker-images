#!/bin/sh
# Runs inside the freshly built image before it is pushed. Exit non-zero to stop the push.
set -e
cat > /tmp/sample.R <<'EOF'
# A normal model with a known answer, sampled by both samplers as a user without a home.
for (p in c("SparseNUTS", "StanEstimators", "posterior", "rstan", "tmbstan", "numDeriv", "R4MFCL")) {
  library(p, character.only = TRUE)
  cat(p, as.character(packageVersion(p)), "\n")
}
library(RTMB)
stopifnot(packageVersion("RTMB") == "3.0", packageVersion("TMB") == "1.9.27")
y <- c(1.2, 0.7, 1.9, 1.4, 0.3, 1.1)
model <- function(p) -sum(dnorm(y, p$mu, 1, log = TRUE)) - dnorm(p$mu, 0, 10, log = TRUE)
obj <- MakeADFun(model, list(mu = 0), silent = TRUE)
centre <- sum(y) / (length(y) + 1 / 100)
spread <- 1 / sqrt(length(y) + 1 / 100)
close_to <- function(x, what) {
  cat(what, "mean", mean(x), "sd", sd(x), "\n")
  stopifnot(abs(mean(x) - centre) < 0.05, abs(sd(x) - spread) < 0.05)
}
fit <- SparseNUTS::sample_snuts(obj, chains = 2, cores = 1, num_warmup = 500, num_samples = 2000, seed = 1, refresh = 0)
close_to(as.data.frame(fit)$mu, "SparseNUTS")
stan <- tmbstan::tmbstan(obj, chains = 2, cores = 1, iter = 2500, warmup = 500, seed = 1, refresh = 0)
close_to(rstan::extract(stan, "mu")$mu, "tmbstan")
EOF
cd /tmp
HOME=/nonexistent setpriv --reuid=65534 --regid=65534 --clear-groups Rscript /tmp/sample.R
test -x /home/mfcl/mfclo64
echo "image test passed"
