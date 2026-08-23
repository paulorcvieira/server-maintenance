#!/usr/bin/env bash

# ============================================================
# SERVER MAINTENANCE - COMMON FUNCTIONS
# ============================================================

set -o pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

# ------------------------------------------------------------
# Load Configuration
# ------------------------------------------------------------

if [[ -f "${SCRIPT_DIR}/config/maintenance.conf" ]]; then
    # shellcheck disable=SC1091
    source "${SCRIPT_DIR}/config/maintenance.conf"
elif [[ -f "${SCRIPT_DIR}/config.env" ]]; then
    # shellcheck disable=SC1091
    source "${SCRIPT_DIR}/config.env"
fi

# ------------------------------------------------------------
# General Variables
# ------------------------------------------------------------

if [[ -f "${SCRIPT_DIR}/VERSION" ]]; then
    VERSION="$(tr -d '[:space:]' < "${SCRIPT_DIR}/VERSION")"
else
    # shellcheck disable=SC2034
    VERSION="${SERVER_MAINTENANCE_VERSION:-1.0.0}"
fi

LOG_DIR="${LOG_DIR:-${SCRIPT_DIR}/logs}"
mkdir -p "$LOG_DIR" 2>/dev/null || LOG_DIR="${SCRIPT_DIR}/logs"
mkdir -p "$LOG_DIR" 2>/dev/null || true

LOCK_FILE="${LOCK_FILE:-/tmp/server-maintenance.lock}"
KEEP_LOGS_DAYS="${KEEP_LOGS_DAYS:-30}"

# ------------------------------------------------------------
# System Info Helpers
# ------------------------------------------------------------

get_hostname() {
    hostname 2>/dev/null || cat /etc/hostname 2>/dev/null || echo "desconhecido"
}

get_os() {
    if [[ -f /etc/os-release ]]; then
        # shellcheck disable=SC1091
        ( . /etc/os-release && echo "${PRETTY_NAME:-Linux}" )
    else
        uname -s 2>/dev/null || echo "Linux"
    fi
}

get_kernel() {
    uname -r 2>/dev/null || echo "desconhecido"
}

get_uptime() {
    if command -v uptime >/dev/null 2>&1; then
        uptime -p 2>/dev/null || uptime
    else
        echo "indisponível"
    fi
}

# ------------------------------------------------------------
# Lock Management
# ------------------------------------------------------------

release_lock() {
    if [[ -f "$LOCK_FILE" ]]; then
        local pid
        pid="$(cat "$LOCK_FILE" 2>/dev/null || true)"
        if [[ "$pid" == "$$" ]]; then
            rm -f "$LOCK_FILE"
        fi
    fi
}

acquire_lock() {
    if [[ -f "$LOCK_FILE" ]]; then
        local existing_pid
        existing_pid="$(cat "$LOCK_FILE" 2>/dev/null || true)"
        if [[ -n "$existing_pid" ]] && kill -0 "$existing_pid" 2>/dev/null; then
            if [[ -t 1 && -n "${RED:-}" ]]; then
                echo -e "${RED}[ERROR]${RESET} Outra instância está em execução (PID: ${existing_pid})." >&2
            else
                echo "[ERROR] Outra instância está em execução (PID: ${existing_pid})." >&2
            fi
            return 1
        fi
    fi

    echo "$$" > "$LOCK_FILE" 2>/dev/null || {
        if [[ -t 1 && -n "${RED:-}" ]]; then
            echo -e "${RED}[ERROR]${RESET} Não foi possível criar o arquivo de lock: ${LOCK_FILE}" >&2
        else
            echo "[ERROR] Não foi possível criar o arquivo de lock: ${LOCK_FILE}" >&2
        fi
        return 1
    }

    trap release_lock EXIT INT TERM
    return 0
}

# ------------------------------------------------------------
# Log Rotation / Cleanup
# ------------------------------------------------------------

cleanup_old_logs() {
    if [[ -d "$LOG_DIR" ]]; then
        find "$LOG_DIR" -type f -name 'maintenance_*.log' -mtime +"${KEEP_LOGS_DAYS}" -delete 2>/dev/null || true
    fi
}

# ------------------------------------------------------------
# Permissions Check
# ------------------------------------------------------------

require_sudo() {
    if [[ "$EUID" -eq 0 ]]; then
        return 0
    fi

    if ! command -v sudo >/dev/null 2>&1; then
        if [[ -t 1 && -n "${RED:-}" ]]; then
            echo -e "${RED}[ERROR]${RESET} O comando sudo não foi encontrado." >&2
        else
            echo "[ERROR] O comando sudo não foi encontrado." >&2
        fi
        return 1
    fi

    if ! sudo -v 2>/dev/null; then
        if [[ -t 1 && -n "${RED:-}" ]]; then
            echo -e "${RED}[ERROR]${RESET} Privilégios de sudo são necessários." >&2
        else
            echo "[ERROR] Privilégios de sudo são necessários." >&2
        fi
        return 1
    fi

    return 0
}

require_root() {
    require_sudo
}

# ------------------------------------------------------------
# Confirmation Prompt
# ------------------------------------------------------------

confirm() {
    local prompt_msg="${1:-Deseja continuar?}"
    local response

    if [[ "${APT_NONINTERACTIVE:-false}" == "true" ]]; then
        return 0
    fi

    read -r -p "${prompt_msg} [s/N]: " response
    case "$response" in
        [sS]|[yY]|[sS][iI][mM]|[yY][eE][sS])
            return 0
            ;;
        *)
            return 1
            ;;
    esac
}