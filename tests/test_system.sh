#!/usr/bin/env bash

# ============================================================
# SERVER MAINTENANCE - SYSTEM TESTS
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
source "${SCRIPT_DIR}/lib/system.sh"

echo "=== Executando Testes: System ==="

test_show_system_info_callable() {
    assert_exists show_system_info
}

test_check_resources_callable() {
    assert_exists check_resources
}

test_check_unattended_callable() {
    assert_exists check_unattended
}

test_check_services_callable() {
    assert_exists check_services
}

test_cleanup_system_callable() {
    assert_exists cleanup_system
}

test_get_root_disk_usage() {
    assert_exists get_root_disk_usage
    local usage
    usage="$(get_root_disk_usage)"
    [[ "$usage" =~ ^[0-9]+$ ]]
}

test_get_memory_usage() {
    assert_exists get_memory_usage
    local usage
    usage="$(get_memory_usage)"
    [[ "$usage" =~ ^[0-9]+$ ]]
}

run_test test_show_system_info_callable
run_test test_check_resources_callable
run_test test_check_unattended_callable
run_test test_check_services_callable
run_test test_cleanup_system_callable
run_test test_get_root_disk_usage
run_test test_get_memory_usage

finish_suite