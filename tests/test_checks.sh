#!/usr/bin/env bash

# ============================================================
# SERVER MAINTENANCE - CHECKS TESTS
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
# shellcheck source=/dev/null
source "${SCRIPT_DIR}/lib/reboot.sh"
# shellcheck source=/dev/null
source "${SCRIPT_DIR}/lib/system.sh"
# shellcheck source=/dev/null
source "${SCRIPT_DIR}/lib/checks.sh"

echo "=== Executando Testes: Checks ==="

test_check_root_callable() {
    assert_exists check_root
}

test_check_os_callable() {
    assert_exists check_os
}

test_check_disk_space_callable() {
    assert_exists check_disk_space
}

test_check_memory_callable() {
    assert_exists check_memory
}

test_check_load_callable() {
    assert_exists check_load
}

test_check_apt_callable() {
    assert_exists check_apt
}

test_check_package_integrity_callable() {
    assert_exists check_package_integrity
}

test_check_server_callable() {
    assert_exists check_server
}

run_test test_check_root_callable
run_test test_check_os_callable
run_test test_check_disk_space_callable
run_test test_check_memory_callable
run_test test_check_load_callable
run_test test_check_apt_callable
run_test test_check_package_integrity_callable
run_test test_check_server_callable

finish_suite
