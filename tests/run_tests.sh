#!/usr/bin/env bash

# ============================================================
# SERVER MAINTENANCE - TEST RUNNER
# ============================================================

set -o pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

echo "============================================================"
echo " EXECUTANDO SUÍTE DE TESTES"
echo "============================================================"
echo

SUITES_FAILED=0
SUITES_PASSED=0

for test_file in "${SCRIPT_DIR}/tests"/test_*.sh; do
    if [[ "$(basename "$test_file")" == "test_helper.sh" ]]; then
        continue
    fi

    echo "------------------------------------------------------------"
    if bash "$test_file"; then
        ((SUITES_PASSED++))
    else
        ((SUITES_FAILED++))
    fi
    echo
done

echo "============================================================"
echo " RESUMO FINAL"
echo "============================================================"
echo "Suítes aprovadas: $SUITES_PASSED"
echo "Suítes com falhas: $SUITES_FAILED"
echo

if [[ "$SUITES_FAILED" -gt 0 ]]; then
    exit 1
fi

exit 0
