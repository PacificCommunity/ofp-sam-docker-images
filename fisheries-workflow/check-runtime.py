"""Check that the image holds exactly the versions in packages.lock.json.

Used by install-runtime.py at build time and by test.sh before publication.
Prints the observed versions as JSON; exits non-zero on any difference.

    python3 check-runtime.py [path/to/packages.lock.json]
"""
import json
import subprocess
import sys
from pathlib import Path

# DESCRIPTION strings, not packageVersion(), which writes 1.7-8 as 1.7.8.
R_VERSIONS = '''
a <- commandArgs(TRUE)
cat(jsonlite::toJSON(c(list(R = as.character(getRversion())),
  setNames(lapply(a, function(x) utils::packageDescription(x)$Version), a)), auto_unbox = TRUE))
'''


def observed(lock):
    names = [package['name'] for package in lock['packages']]
    versions = json.loads(subprocess.check_output(['Rscript', '--vanilla', '-e', R_VERSIONS, *names], text=True))
    versions['quarto'] = subprocess.check_output(['quarto', '--version'], text=True).strip()
    return versions


def main(path):
    lock = json.loads(Path(path).read_text())
    expected = {'R': lock['r_version'], 'quarto': lock['quarto_version'],
                **{package['name']: package['version'] for package in lock['packages']}}
    found = observed(lock)
    wrong = {name: {'lock': version, 'image': found.get(name)} for name, version in expected.items() if found.get(name) != version}
    if wrong:
        sys.exit(f"versions differ from the lock: {json.dumps(wrong)}")
    print(json.dumps(found, sort_keys=True))


if __name__ == '__main__':
    main(sys.argv[1] if len(sys.argv) > 1 else Path(__file__).with_name('packages.lock.json'))
