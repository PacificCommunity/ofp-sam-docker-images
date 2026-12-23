#!/bin/sh
# The publishing workflow runs this inside the freshly built image; exit
# non-zero to stop the push. Run outside a container, it builds the image first:
#   bash tuna-flow/test.sh
set -e
if [ ! -f /.dockerenv ]; then
  folder="$(cd "$(dirname "$0")" && pwd)"
  docker build -t tuna-flow:test "$folder"
  exec docker run --rm -v "$folder/test.sh:/tmp/image-test.sh:ro" \
    --entrypoint /bin/sh tuna-flow:test /tmp/image-test.sh
fi

work="$(mktemp -d)"
cat > "$work/fit.R" <<'RS'
options(warn = 2) # a version mismatch between TMB, RTMB and Matrix is only a warning
cat(R.version.string, "\n")
stopifnot(
  getRversion() == "4.6.2",
  packageVersion("TMB") == "1.9.27",
  packageVersion("RTMB") == "3.0"
)
for (p in c(
  "TMB", "RTMB", "devtools", "numDeriv", "posterior", "testthat", "sf",
  "FLCore", "FLR4MFCL", "CondorBox", "tandoori", "vip"
)) {
  suppressPackageStartupMessages(loadNamespace(p))
  cat(p, as.character(packageVersion(p)), "\n")
}
listed <- read.delim("/usr/local/share/tuna-flow/r-packages.tsv", colClasses = "character")
stopifnot(setequal(listed$Package, rownames(installed.packages())))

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
cat > "$work/report.qmd" <<'QMD'
---
title: "Report check"
format:
  html: default
  pdf:
    pdf-engine: xelatex # the TeX engine this image installs fonts for
---

```{r}
cat("sum:", 40 + 2)
```
QMD

# The MFCL executables are the recorded ones and start on this system: without
# arguments they print their usage and stop.
for exe in mfclo64 mfclo64_2023_diagnostic_2.2.2.0; do
  test -x "/home/mfcl/$exe"
  sha="$(grep -oE '[0-9a-f]{64}' "/home/mfcl/$exe.version" | head -n 1)"
  echo "$sha  /home/mfcl/$exe" | sha256sum -c -
  (cd "$work" && "/home/mfcl/$exe" 2>&1 || true) | grep -q '^Usage  progname datafile'
done
test "$(sha256sum < "$MFCL_EXECUTABLE")" = "$MFCL_EXECUTABLE_SHA256  -"

(cd "$work" && quarto render report.qmd --to html --quiet && grep -q 'sum: 42' report.html)
(cd "$work" && quarto render report.qmd --to pdf --quiet && test -s report.pdf)
echo "quarto $(quarto --version): html and pdf rendered"

# As a user without a home folder, who must be able to use every package.
chmod -R a+rX "$work"
cd "$work"
HOME=/nonexistent setpriv --reuid=65534 --regid=65534 --clear-groups Rscript fit.R
echo "image test passed"
