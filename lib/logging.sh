#!/usr/bin/env bash

# ============================================================
# SERVER MAINTENANCE - LOGGING
# ============================================================

set -o pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

LOG_DIR="${LOG_DIR:-${SCRIPT_DIR}/logs}"
mkdir -p "$LOG_DIR" 2>/dev/null || true

TIMESTAMP="$(date '+%Y-%m-%d_%H-%M-%S')"
LOG_FILE="${LOG_DIR}/maintenance_${TIMESTAMP}.log"

log_raw() {
    local message="$1"
    echo "$(date '+%Y-%m-%d %H:%M:%S') | ${message}" >> "$LOG_FILE" 2>/dev/null || true
}

log() {
    local message="$1"
    echo "$message"
    log_raw "$message"
}

info() {
    local message="$1"
    echo -e "${CYAN}[INFO]${RESET} ${message}"
    log_raw "[INFO] ${message}"
}

success() {
    local message="$1"
    echo -e "${GREEN}[OK]${RESET} ${message}"
    log_raw "[OK] ${message}"
}

warning() {
    local message="$1"
    echo -e "${YELLOW}[WARN]${RESET} ${message}"
    log_raw "[WARN] ${message}"
}

error() {
    local message="$1"
    echo -e "${RED}[ERROR]${RESET} ${message}" >&2
    log_raw "[ERROR] ${message}"
}

step() {
    local message="$1"
    echo -e "${BOLD}${BLUE}==>${RESET} ${WHITE}${message}${RESET}"
    log_raw "[STEP] ${message}"
}

# Compatibilidade com prefixo log_*
log_info() {
    info "$@"
}

log_success() {
    success "$@"
}

log_warning() {
    warning "$@"
}

log_error() {
    error "$@"
}

log_step() {
    step "$@"
}

section() {
    local title="$1"

    echo
    echo -e "${BLUE}============================================================${RESET}"
    echo -e "${WHITE} ${title}${RESET}"
    echo -e "${BLUE}============================================================${RESET}"
    echo

    log_raw "===== ${title} ====="
}

separator() {
    echo "------------------------------------------------------------"
}