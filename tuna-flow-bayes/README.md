# tuna-flow-bayes

`tuna-flow` with the R packages for Bayesian sampling of RTMB models by NUTS.

```bash
docker pull ghcr.io/pacificcommunity/tuna-flow-bayes:latest
docker run --rm -it -v "$PWD":/work ghcr.io/pacificcommunity/tuna-flow-bayes:latest bash
```

Contents:

- base: `ghcr.io/pacificcommunity/tuna-flow:v2.7`, pinned by digest (R 4.6.1,
  RTMB 3.0, TMB 1.9.27, Ubuntu 24.04, MFCL; see `tuna-flow/README.md`). The build stops if a package
  of the base changes.
- `SparseNUTS`, `StanEstimators` and `R4MFCL`, each from GitHub at the commit
  named in the `Dockerfile`
- `StanEstimators` is compiled with the headers of RcppEigen 0.3.4.0.2, because its
  Stan Math does not compile with Eigen 5; the image itself keeps the base's RcppEigen
- `rstan`, `tmbstan`, `posterior`, `numDeriv` and what they need, from the CRAN
  snapshot of 2026-12-22 that the base uses

`test.sh` samples a normal model with a known mean and standard deviation with
SparseNUTS and with tmbstan, as a user without a home folder.
