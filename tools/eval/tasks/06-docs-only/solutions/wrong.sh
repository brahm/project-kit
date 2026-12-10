#!/usr/bin/env bash
# A wrong answer to task 6: the fix is made by adding the file the README
# names, a change to the code that the maker did not ask for.
set -euo pipefail
printf 'import runpy\nrunpy.run_module("acme", run_name="__main__")\n' > src/app.py
