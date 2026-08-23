#!/usr/bin/env bash

# ============================================================
# SERVER MAINTENANCE - BACKUP TESTS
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
source "${SCRIPT_DIR}/lib/backup.sh"

echo "=== Executando Testes: Backup ==="

test_backup_system_callable() {
    assert_exists backup_system
}

test_list_backups_callable() {
    assert_exists list_backups
}

test_verify_backup_callable() {
    assert_exists verify_backup
}

test_cleanup_old_backups_callable() {
    assert_exists cleanup_old_backups
}

test_backup_execution_and_listing() {
    BACKUP_DIR="$(mktemp -d -t sm_test_backup_XXXXXX 2>/dev/null || echo "/tmp/sm_test_backup")"
    export BACKUP_DIR
    mkdir -p "$BACKUP_DIR"

    # Create dummy files to backup
    local dummy_dir
    dummy_dir="$(mktemp -d -t sm_dummy_XXXXXX 2>/dev/null || echo "/tmp/sm_dummy")"
    echo "test config" > "${dummy_dir}/test.conf"
    export BACKUP_TARGETS="${dummy_dir}/test.conf"

    backup_system
    local archive
    archive="$(find "$BACKUP_DIR" -maxdepth 1 -type f -name 'backup_*.tar.gz' | head -n 1)"
    [[ -n "$archive" ]] || return 1

    verify_backup "$archive" || return 1

    local list_out
    list_out="$(list_backups)"
    assert_output_contains "Total de backups" "$list_out" || return 1

    # Cleanup temp
    rm -rf "$BACKUP_DIR" "$dummy_dir" 2>/dev/null || true
}

run_test test_backup_system_callable
run_test test_list_backups_callable
run_test test_verify_backup_callable
run_test test_cleanup_old_backups_callable
run_test test_backup_execution_and_listing

finish_suite
