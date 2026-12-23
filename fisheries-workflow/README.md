# Fisheries workflow

R, RTMB and Quarto environment for the fisheries workflow demonstration.
All data preparation, GLM CPUE analyses, surplus-production assessments,
MSE projections and QMD report jobs run inside this image. Packages are
installed when the image is built, so an analysis needs no package downloads.

The runtime contains R 4.6.2, RTMB 3.0, TMB 1.9.27, RcppEigen 0.5.0.1-1, Matrix 1.7-8,
jsonlite 2.1.0, Quarto 1.11.10 and its R reporting packages, on the
rocker/r-ver 4.6.2 base. `packages.lock.json` pins every installed R source
package with its SHA-256; `check-runtime.py` stops the build, and `test.sh`
the publication, if any installed version differs from the lock. Python
coordinates jobs, records and SQLite files. `/opt/fisheries-runtime/runtime.json`
records the R, Quarto, R package, recommended package, Python, SQLite and
system package versions, and `/opt/fisheries-runtime/r-packages.tsv` those of
every installed R package. The locked versions were current on CRAN on
2026-12-23. `test.sh` runs as a user without a home folder, as the
workflow's jobs do, and checks a random-effects RTMB fit with warnings treated
as errors and Quarto HTML and Typst PDF renders. System packages come from the
base image's Ubuntu release and are recorded, not pinned.
Version `v1.1` has R 4.6.0, RTMB 2.0 and TMB 1.9.25; `v1.2` has R 4.6.0, RTMB 3.0,
TMB 1.9.27 and Quarto 1.9.37. Compare results before moving a job from one
version to another.

Analysis code and synthetic data are supplied by the demo checkout or release,
so their revisions can be recorded independently of the software image.
The publishing workflow creates the next version tag and `latest`.
This revision is intended for `ghcr.io/pacificcommunity/fisheries-workflow:v1.3`.
Use the resolved digest for execution and retain it with each job record.
The published image uses Linux amd64; ARM machines require amd64 emulation.

## Run the demonstration

From a checkout or unpacked release:

```bash
image="ghcr.io/pacificcommunity/fisheries-workflow:v1.3"
docker pull --platform linux/amd64 "$image"
runtime_image="$(docker inspect --format '{{index .RepoDigests 0}}' "$image")"
mkdir -p outputs
docker run --rm --platform linux/amd64 --network none \
  --user "$(id -u):$(id -g)" \
  --env PAPER_RUNTIME_IMAGE="$runtime_image" \
  --volume "$PWD:/workspace:ro" --volume "$PWD/outputs:/outputs" \
  --workdir /workspace "$runtime_image" \
  python run.py --output /outputs
```

Open `outputs/assessment_report/report.html`. Each report retains the inputs
and source records used by its corresponding analysis. To check the mounted
source, use the same resolved image and `PAPER_RUNTIME_IMAGE` environment
variable with `python -m unittest discover -s tests -v`.

The hosted demonstration pulls the immutable image and runs `cloud/run.py`
inside it. Offline reader files display preserved results; they do not execute
new analyses. Keep the image and original source/input files to repeat a run.
