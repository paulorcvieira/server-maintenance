#!/usr/bin/env bash

# ============================================================
# SERVER MAINTENANCE - COMMON TESTS
# ============================================================

set -o pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

# Load test helper and modules
# shellcheck source=/dev/null
source "${SCRIPT_DIR}/tests/test_helper.sh"
# shellcheck source=/dev/null
source "${SCRIPT_DIR}/lib/colors.sh"
# shellcheck source=/dev/null
source "${SCRIPT_DIR}/lib/logging.sh"
# shellcheck source=/dev/null
source "${SCRIPT_DIR}/lib/common.sh"

echo "=== Executando Testes: Common ==="

test_get_hostname() {
    assert_exists get_hostname
    local h
    h="$(get_hostname)"
    [[ -n "$h" ]]
}

test_get_os() {
    assert_exists get_os
    local os
    os="$(get_os)"
    [[ -n "$os" ]]
}

test_get_kernel() {
    assert_exists get_kernel
    local k
    k="$(get_kernel)"
    [[ -n "$k" ]]
}

test_get_uptime() {
    assert_exists get_uptime
    local u
    u="$(get_uptime)"
    [[ -n "$u" ]]
}

test_acquire_and_release_lock() {
    assert_exists acquire_lock
    assert_exists release_lock

    acquire_lock
    [[ -f "$LOCK_FILE" ]] || return 1
    release_lock
    [[ ! -f "$LOCK_FILE" ]] || return 1
}

run_test test_get_hostname
run_test test_get_os
run_test test_get_kernel
run_test test_get_uptime
run_test test_acquire_and_release_lock

finish_suite
