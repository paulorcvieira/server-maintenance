#!/usr/bin/env bash

# ============================================================
# SERVER MAINTENANCE - CHECKS MODULE
# ============================================================

set -o pipefail

check_root() {
    if [[ "$EUID" -eq 0 ]]; then
        info "Executando como root."
    else
        info "Executando com usuário: $(whoami) (sudo verificado)."
    fi
}

check_os() {
    info "Sistema operacional: $(get_os)"
    info "Kernel: $(get_kernel)"
}

check_disk_space() {
    local disk_usage
    disk_usage="$(get_root_disk_usage)"
    if (( disk_usage >= DISK_CRITICAL_PERCENT )); then
        error "DISCO CRÍTICO: ${disk_usage}% utilizado."
    elif (( disk_usage >= DISK_WARNING_PERCENT )); then
        warning "DISCO ALTO: ${disk_usage}% utilizado."
    else
        success "Uso de disco normal: ${disk_usage}%."
    fi
}

check_memory() {
    local memory_usage
    memory_usage="$(get_memory_usage)"
    if (( memory_usage >= MEMORY_CRITICAL_PERCENT )); then
        error "MEMÓRIA CRÍTICA: ${memory_usage}%."
    elif (( memory_usage >= MEMORY_WARNING_PERCENT )); then
        warning "MEMÓRIA ALTA: ${memory_usage}%."
    else
        success "Uso de memória normal: ${memory_usage}%."
    fi
}

check_load() {
    local load
    load="$(uptime | awk -F'load average:' '{print $2}' 2>/dev/null || uptime)"
    info "Load average: ${load}"
}

check_apt() {
    if command -v apt >/dev/null 2>&1; then
        success "Gerenciador APT disponível."
    else
        error "Gerenciador APT não encontrado."
    fi
}

check_server() {
    section "ESTADO DO SERVIDOR"

    info "Hostname:"
    get_hostname

    echo
    info "Sistema operacional:"
    get_os

    echo
    info "Kernel:"
    get_kernel

    echo
    info "Uptime:"
    get_uptime

    echo
    info "Memória:"
    free -h 2>/dev/null || true

    echo
    info "Disco:"
    df -h / 2>/dev/null || true

    echo
    info "Load average:"
    uptime 2>/dev/null || true

    echo
    info "Processos com maior consumo de memória:"
    ps aux --sort=-%mem 2>/dev/null | head -n 11 || true

    echo
    info "Status do SSH:"
    systemctl is-active ssh.service 2>/dev/null || systemctl is-active sshd.service 2>/dev/null || true

    echo
    check_reboot_status

    echo
    check_package_integrity
}

check_package_integrity() {
    info "Verificando pacotes com problemas..."

    local audit
    audit="$(dpkg --audit 2>/dev/null || true)"

    if [[ -z "$audit" ]]; then
        success "dpkg não encontrou problemas."
    else
        warning "dpkg encontrou possíveis problemas:"
        echo "$audit"
    fi
}

check_reboot_required() {
    check_reboot_status
}