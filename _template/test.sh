#!/bin/sh
# Runs inside the freshly built image before it is pushed. Exit non-zero to stop the push.
set -e
Rscript -e 'stopifnot(requireNamespace("jsonlite", quietly = TRUE))'
echo "image test passed"
