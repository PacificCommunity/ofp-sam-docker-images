"""Install checked R source packages and verify the complete execution image."""
import hashlib
import json
from pathlib import Path
import platform
import shutil
import sqlite3
import subprocess
import tempfile
import time
import urllib.error
import urllib.request

import importlib.util

ROOT = Path(__file__).resolve().parent
lock = json.loads((ROOT / 'packages.lock.json').read_text())
spec = importlib.util.spec_from_file_location('check_runtime', ROOT / 'check-runtime.py')
check = importlib.util.module_from_spec(spec)
spec.loader.exec_module(check)


def download(package, attempts=4):
    """CRAN moves a source package to its Archive folder when a newer version
    appears, so try the current location, then the archive; retry other errors."""
    for attempt in range(attempts):
        for url in (package['url'], package['archive_url']):
            try:
                with urllib.request.urlopen(url, timeout=120) as response:
                    return response.read()
            except urllib.error.HTTPError as error:
                if error.code == 404:
                    continue
                failure = error
                break
            except (urllib.error.URLError, TimeoutError) as error:
                failure = error
                break
        else:
            raise RuntimeError(f"{package['filename']} is at neither CRAN location")
        time.sleep(5 * (attempt + 1))
    raise RuntimeError(f"{package['filename']}: {failure}")


with tempfile.TemporaryDirectory() as directory:
    for package in lock['packages']:
        archive = Path(directory, package['filename'])
        archive.write_bytes(download(package))
        assert hashlib.sha256(archive.read_bytes()).hexdigest() == package['sha256'], package['name']
        subprocess.run(['R', 'CMD', 'INSTALL', '--no-multiarch', str(archive)], check=True)
    check.main(ROOT / 'packages.lock.json')
    subprocess.run(['Rscript', '--vanilla', '-e', '''
options(warn = 2)
library(RTMB)
objective <- function(p) (p$mu - 2)^2
ad <- MakeADFun(objective, list(mu = 0), silent = TRUE)
fit <- nlminb(ad$par, ad$fn, ad$gr)
stopifnot(fit$convergence == 0, abs(fit$par[[1]] - 2) < 1e-8)
'''], check=True)
    report = Path(directory, 'smoke.qmd')
    shutil.copyfile(ROOT / 'smoke.qmd', report)
    subprocess.run(['quarto', 'render', str(report), '--to', 'html', '--quiet'], check=True)
    rendered = report.with_suffix('.html').read_text()
    assert 'RTMB fit checked' in rendered and 'Container report checked' in rendered
    observed = check.observed(lock)
    recommended = json.loads(subprocess.check_output(['Rscript', '--vanilla', '-e', '''
ip <- installed.packages(fields = "Version")
ip <- ip[ip[, "Priority"] %in% "recommended" & !duplicated(ip[, "Package"]), , drop = FALSE]
cat(jsonlite::toJSON(as.list(setNames(ip[, "Version"], ip[, "Package"])), auto_unbox = TRUE))
'''], text=True))
    system = dict(line.split('\t', 1) for line in subprocess.check_output(
        ['dpkg-query', '-W', '-f', '${Package}\\t${Version}\\n'], text=True).splitlines())
    runtime = {'r': observed.pop('R'), 'quarto': observed.pop('quarto'), 'packages': observed,
               'recommended_packages': recommended, 'python': platform.python_version(),
               'sqlite': sqlite3.sqlite_version, 'platform': platform.platform(), 'system_packages': system}
    (ROOT / 'runtime.json').write_text(json.dumps(runtime, indent=2, sort_keys=True) + '\n')
    subprocess.run(['Rscript', '--vanilla', '-e', '''
ip <- installed.packages()[, c("Package", "Version", "LibPath")]
write.table(ip[order(ip[, 1], ip[, 3]), ], commandArgs(TRUE), sep = "\\t",
  row.names = FALSE, quote = FALSE)
''', str(ROOT / 'r-packages.tsv')], check=True)
    print(json.dumps({k: v for k, v in runtime.items() if k != 'system_packages'}, sort_keys=True))
