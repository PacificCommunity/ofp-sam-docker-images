# kimsa-test

`tuna-flow` with the TMB and RTMB versions that KIMSA needs, for running its
tests. KIMSA is not in the image: each job installs it at run time.

```bash
docker pull ghcr.io/pacificcommunity/kimsa-test:latest
docker run --rm -it -v "$PWD":/work ghcr.io/pacificcommunity/kimsa-test:latest bash
```

Contents:

- base: `ghcr.io/pacificcommunity/tuna-flow:v2.5`, pinned by digest (R 4.6.0,
  Ubuntu 24.04, MFCL; see `tuna-flow/README.md`)
- compiled from the CRAN source archives, checked by SHA-256: `TMB` 1.9.25
  (base: 1.9.21), then `RTMB` 2.0 (base: 1.9)
- added from the CRAN snapshot of 2026-06-23 that the base uses: `devtools`
  2.5.2, `numDeriv` 2016.8-1.1, `posterior` 1.7.0 and what they need

`RTMB` is the only package of the base that compiles against the TMB headers, so
nothing else was rebuilt; `tmbstan` and `SparseNUTS` are not in the base. The
build stops if another such package appears, or if any package of the base other
than `TMB` and `RTMB` changes.

`test.sh` checks the TMB and RTMB versions, loads the packages above and fits a
normal model with a known answer, as a user without a home folder.
