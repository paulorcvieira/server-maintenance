#!/usr/bin/env bash

# ============================================================
# SERVER MAINTENANCE - DOCKER TESTS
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
source "${SCRIPT_DIR}/lib/docker.sh"

echo "=== Executando Testes: Docker ==="

test_check_docker_callable() {
    assert_exists check_docker
}

test_check_critical_containers_callable() {
    assert_exists check_critical_containers
}

test_docker_cleanup_callable() {
    assert_exists docker_cleanup
}

test_docker_module_functions() {
    assert_exists check_docker
    assert_exists check_critical_containers
    assert_exists docker_cleanup
}

run_test test_check_docker_callable
run_test test_check_critical_containers_callable
run_test test_docker_cleanup_callable
run_test test_docker_module_functions

finish_suite