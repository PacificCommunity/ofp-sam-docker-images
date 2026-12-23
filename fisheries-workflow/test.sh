#!/bin/sh
# Runs inside the freshly built image before it is pushed. Exit non-zero to stop the push.
# Checks the pinned versions, a small RTMB fit, and HTML and Typst PDF renders,
# which is what the workflow's jobs and reports use.
set -eu
lock=/opt/fisheries-runtime/packages.lock.json
python3 - "$lock" <<'PY'
import json, subprocess, sys
lock = json.load(open(sys.argv[1]))
names = [p["name"] for p in lock["packages"]]
got = json.loads(subprocess.check_output(["Rscript", "--vanilla", "-e",
    'a <- commandArgs(TRUE); cat(jsonlite::toJSON(c(list(R = as.character(getRversion())), '
    'setNames(lapply(a, function(x) utils::packageDescription(x)$Version), a)), auto_unbox = TRUE))', *names], text=True))
want = {"R": lock["r_version"], **{p["name"]: p["version"] for p in lock["packages"]}}
assert got == want, {k: (got.get(k), v) for k, v in want.items() if got.get(k) != v}
quarto = subprocess.check_output(["quarto", "--version"], text=True).strip()
assert quarto == lock["quarto_version"], quarto
print("versions:", got["R"], "RTMB", got["RTMB"], "TMB", got["TMB"], "Quarto", quarto)
PY
work=$(mktemp -d)
cp /opt/fisheries-runtime/smoke.qmd "$work/"
cd "$work"
quarto render smoke.qmd --to html --quiet
grep -q "RTMB fit checked" smoke.html
quarto render smoke.qmd --to typst --output smoke.pdf --quiet
head -c 5 smoke.pdf | grep -q "%PDF-"
python3 -c "import sqlite3; sqlite3.connect(':memory:').execute('select 1')"
echo "image test passed"
