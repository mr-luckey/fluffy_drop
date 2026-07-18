#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
if rg -n "setState\s*\(" lib; then
  echo "FAIL: setState found in lib/"
  exit 1
fi
echo "OK: no setState in lib/"
exit 0
