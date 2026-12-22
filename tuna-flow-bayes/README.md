# tuna-flow-bayes

`tuna-flow` with the R packages for Bayesian sampling of RTMB models by NUTS.

```bash
docker pull ghcr.io/pacificcommunity/tuna-flow-bayes:latest
docker run --rm -it -v "$PWD":/work ghcr.io/pacificcommunity/tuna-flow-bayes:latest bash
```

Contents:

- base: `ghcr.io/pacificcommunity/tuna-flow:v2.5`, pinned by digest (R 4.6.0,
  Ubuntu 24.04, MFCL; see `tuna-flow/README.md`). The build stops if a package
  of the base changes.
- `SparseNUTS`, `StanEstimators` and `R4MFCL`, each from GitHub at the commit
  named in the `Dockerfile`
- `rstan`, `tmbstan`, `posterior`, `numDeriv` and what they need, from the CRAN
  snapshot of 2026-06-23 that the base uses

`test.sh` samples a normal model with a known mean and standard deviation with
SparseNUTS and with tmbstan, as a user without a home folder.
