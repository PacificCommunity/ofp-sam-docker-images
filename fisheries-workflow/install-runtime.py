"""Install checked R source packages and verify the complete execution image."""
import hashlib
import json
from pathlib import Path
import platform
import shutil
import sqlite3
import subprocess
import tempfile
import urllib.error
import urllib.request

ROOT = Path(__file__).resolve().parent
lock = json.loads((ROOT / 'packages.lock.json').read_text())


def download(package):
    """CRAN moves a source package to its Archive folder when a newer version
    appears; try the current location first, then the archive."""
    for url in (package['url'], package['archive_url']):
        try:
            with urllib.request.urlopen(url, timeout=120) as response:
                return response.read()
        except urllib.error.HTTPError as error:
            if error.code != 404:
                raise
    raise RuntimeError(f"{package['filename']} is at neither CRAN location")

with tempfile.TemporaryDirectory() as directory:
    for package in lock['packages']:
        archive = Path(directory, package['filename'])
        archive.write_bytes(download(package))
        assert hashlib.sha256(archive.read_bytes()).hexdigest() == package['sha256'], package['name']
        subprocess.run(['R', 'CMD', 'INSTALL', '--no-multiarch', str(archive)], check=True)
    expected = {package['name']: package['version'] for package in lock['packages']}
    installed = json.loads(subprocess.check_output(['Rscript', '--vanilla', '-e', '''
cat(jsonlite::toJSON(c(list(R = as.character(getRversion())), lapply(commandArgs(TRUE),
  function(x) utils::packageDescription(x)$Version) |> setNames(commandArgs(TRUE))), auto_unbox = TRUE))
''', *expected], text=True))
    assert installed == {'R': lock['r_version'], **expected}, installed
    subprocess.run(['Rscript', '--vanilla', '-e', '''
library(RTMB)
objective <- function(p) (p$mu - 2)^2
ad <- MakeADFun(objective, list(mu = 0), silent = TRUE)
fit <- nlminb(ad$par, ad$fn, ad$gr)
stopifnot(fit$convergence == 0, abs(fit$par[[1]] - 2) < 1e-8)
'''], check=True)
    quarto = subprocess.check_output(['quarto', '--version'], text=True).strip()
    assert quarto == lock['quarto_version'], quarto
    report = Path(directory, 'smoke.qmd')
    shutil.copyfile(ROOT / 'smoke.qmd', report)
    subprocess.run(['quarto', 'render', str(report), '--to', 'html', '--quiet'], check=True)
    rendered = report.with_suffix('.html').read_text()
    assert 'RTMB fit checked' in rendered and 'Container report checked' in rendered
    observed = json.loads(subprocess.check_output(['Rscript', '--vanilla', '-e', '''
cat(jsonlite::toJSON(list(r = as.character(getRversion()),
  packages = as.list(vapply(c("RTMB", "TMB", "RcppEigen", "jsonlite", "knitr", "rmarkdown", "Matrix", "MASS"),
    function(x) as.character(packageVersion(x)), ""))), auto_unbox = TRUE))
'''], text=True))
    observed.update(python=platform.python_version(), sqlite=sqlite3.sqlite_version,
                    quarto=quarto, platform=platform.platform())
    (ROOT / 'runtime.json').write_text(json.dumps(observed, indent=2) + '\n')
    print(json.dumps(observed, sort_keys=True))
