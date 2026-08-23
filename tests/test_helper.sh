#!/usr/bin/env bash

# ============================================================
# SERVER MAINTENANCE - TEST HELPER
# ============================================================

set -o pipefail

TEST_COUNT=0
TEST_PASSED=0
TEST_FAILED=0

# Use scratch directory for test logs
LOG_DIR="$(mktemp -d -t sm_test_logs_XXXXXX 2>/dev/null || echo "/tmp/sm_test_logs")"
export LOG_DIR
mkdir -p "$LOG_DIR" 2>/dev/null || true
LOCK_FILE="$(mktemp -t sm_test_lock_XXXXXX 2>/dev/null || echo "/tmp/sm_test.lock")"
export LOCK_FILE

cleanup_test_env() {
    rm -rf "$LOG_DIR" "$LOCK_FILE" 2>/dev/null || true
}
trap cleanup_test_env EXIT

assert_exists() {
    local fn_name="$1"
    if declare -F "$fn_name" >/dev/null 2>&1; then
        return 0
    else
        echo "    [FAIL] Função '$fn_name' não está definida." >&2
        return 1
    fi
}

assert_equal() {
    local expected="$1"
    local actual="$2"
    local message="${3:-}"

    if [[ "$expected" == "$actual" ]]; then
        return 0
    else
        echo "    [FAIL] Esperado '$expected', obtido '$actual'. $message" >&2
        return 1
    fi
}

assert_output_contains() {
    local substring="$1"
    local output="$2"
    local message="${3:-}"

    if [[ "$output" == *"$substring"* ]]; then
        return 0
    else
        echo "    [FAIL] Saída não contém '$substring'. $message" >&2
        return 1
    fi
}

run_test() {
    local test_fn="$1"
    ((TEST_COUNT++))

    echo -n "  - $test_fn... "
    if "$test_fn"; then
        echo "OK"
        ((TEST_PASSED++))
    else
        echo "FALHOU"
        ((TEST_FAILED++))
    fi
}

finish_suite() {
    echo
    echo "Resultado da suíte: ${TEST_PASSED}/${TEST_COUNT} testes passaram."
    if [[ "$TEST_FAILED" -gt 0 ]]; then
        return 1
    fi
    return 0
}
