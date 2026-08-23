#!/usr/bin/env bash

# ============================================================
# SERVER MAINTENANCE - REBOOT TESTS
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

echo "=== Executando Testes: Reboot ==="

test_reboot_required_callable() {
    assert_exists reboot_required
}

test_show_reboot_reason_callable() {
    assert_exists show_reboot_reason
}

test_check_reboot_status_callable() {
    assert_exists check_reboot_status
}

test_reboot_server_callable() {
    assert_exists reboot_server
}

run_test test_reboot_required_callable
run_test test_show_reboot_reason_callable
run_test test_check_reboot_status_callable
run_test test_reboot_server_callable

finish_suite
