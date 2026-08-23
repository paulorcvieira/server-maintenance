#!/usr/bin/env bash

# ============================================================
# SERVER MAINTENANCE - COLORS
# ============================================================

if [[ -t 1 ]]; then
    # shellcheck disable=SC2034
    RED='\033[0;31m'
    # shellcheck disable=SC2034
    GREEN='\033[0;32m'
    # shellcheck disable=SC2034
    YELLOW='\033[1;33m'
    # shellcheck disable=SC2034
    BLUE='\033[0;34m'
    # shellcheck disable=SC2034
    CYAN='\033[0;36m'
    # shellcheck disable=SC2034
    MAGENTA='\033[0;35m'
    # shellcheck disable=SC2034
    WHITE='\033[1;37m'
    # shellcheck disable=SC2034
    BOLD='\033[1m'
    # shellcheck disable=SC2034
    RESET='\033[0m'
else
    # shellcheck disable=SC2034
    RED=''
    # shellcheck disable=SC2034
    GREEN=''
    # shellcheck disable=SC2034
    YELLOW=''
    # shellcheck disable=SC2034
    BLUE=''
    # shellcheck disable=SC2034
    CYAN=''
    # shellcheck disable=SC2034
    MAGENTA=''
    # shellcheck disable=SC2034
    WHITE=''
    # shellcheck disable=SC2034
    BOLD=''
    # shellcheck disable=SC2034
    RESET=''
fi