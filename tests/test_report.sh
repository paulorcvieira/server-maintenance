#!/usr/bin/env bash

# ============================================================
# SERVER MAINTENANCE - REPORT TESTS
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
source "${SCRIPT_DIR}/lib/report.sh"

echo "=== Executando Testes: Report ==="

test_print_header_callable() {
    assert_exists print_header
    local out
    out="$(print_header "TESTE")"
    assert_output_contains "TESTE" "$out"
}

test_print_separator_callable() {
    assert_exists print_separator
    local out
    out="$(print_separator)"
    assert_output_contains "---" "$out"
}

test_print_success_callable() {
    assert_exists print_success
    local out
    out="$(print_success "OK TEST")"
    assert_output_contains "OK TEST" "$out"
}

test_print_warning_callable() {
    assert_exists print_warning
    local out
    out="$(print_warning "WARN TEST")"
    assert_output_contains "WARN TEST" "$out"
}

test_print_error_callable() {
    assert_exists print_error
    local out
    out="$(print_error "ERR TEST")"
    assert_output_contains "ERR TEST" "$out"
}

test_show_final_summary_callable() {
    assert_exists show_final_summary
    local out
    out="$(show_final_summary "SUCCESS")"
    assert_output_contains "RESUMO DA MANUTENÇÃO" "$out"
}

test_full_maintenance_callable() {
    assert_exists full_maintenance
}

run_test test_print_header_callable
run_test test_print_separator_callable
run_test test_print_success_callable
run_test test_print_warning_callable
run_test test_print_error_callable
run_test test_show_final_summary_callable
run_test test_full_maintenance_callable

finish_suite
