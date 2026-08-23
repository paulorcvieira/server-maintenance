#!/usr/bin/env bash

# ============================================================
# SERVER MAINTENANCE - APT TESTS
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
source "${SCRIPT_DIR}/lib/apt.sh"

echo "=== Executando Testes: APT ==="

test_check_apt_updates_callable() {
    assert_exists check_apt_updates
}

test_update_apt_packages_callable() {
    assert_exists update_apt_packages
}

test_security_updates_callable() {
    assert_exists security_updates
}

test_check_post_update_status_callable() {
    assert_exists check_post_update_status
}

run_test test_check_apt_updates_callable
run_test test_update_apt_packages_callable
run_test test_security_updates_callable
run_test test_check_post_update_status_callable

finish_suite