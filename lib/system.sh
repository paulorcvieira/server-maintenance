#!/usr/bin/env bash

# ============================================================
# SERVER MAINTENANCE - SYSTEM MODULE
# ============================================================

set -o pipefail

# ------------------------------------------------------------
# Show system information
# ------------------------------------------------------------

show_system_info() {
    section "INFORMAÇÕES DO SISTEMA"

    echo "Hostname:"
    get_hostname

    echo
    echo "Sistema operacional:"
    get_os

    echo
    echo "Kernel:"
    get_kernel

    echo
    echo "Arquitetura:"
    uname -m 2>/dev/null || true

    echo
    echo "Uptime:"
    get_uptime

    echo
    echo "Load average:"
    uptime 2>/dev/null || true

    echo
    echo "Memória:"
    free -h 2>/dev/null || true

    echo
    echo "Disco:"
    df -h / 2>/dev/null || true

    echo
    echo "Data:"
    date
}

# ------------------------------------------------------------
# Check disk and memory resources
# ------------------------------------------------------------

check_resources() {
    section "DISCO E MEMÓRIA"

    local disk_usage
    disk_usage="$(get_root_disk_usage)"

    echo "Uso do /:"
    df -h / 2>/dev/null || true

    echo

    if (( disk_usage >= DISK_CRITICAL_PERCENT )); then
        error "DISCO CRÍTICO: ${disk_usage}% utilizado."
    elif (( disk_usage >= DISK_WARNING_PERCENT )); then
        warning "DISCO ALTO: ${disk_usage}% utilizado."
    else
        success "Uso de disco normal: ${disk_usage}%."
    fi

    echo

    local memory_usage
    memory_usage="$(get_memory_usage)"

    echo "Memória:"
    free -h 2>/dev/null || true

    echo

    if (( memory_usage >= MEMORY_CRITICAL_PERCENT )); then
        error "MEMÓRIA CRÍTICA: ${memory_usage}%."
    elif (( memory_usage >= MEMORY_WARNING_PERCENT )); then
        warning "MEMÓRIA ALTA: ${memory_usage}%."
    else
        success "Uso de memória normal: ${memory_usage}%."
    fi

    echo
    echo "Top processos por memória:"
    ps aux --sort=-%mem 2>/dev/null | head -n 8 || true
}

# ------------------------------------------------------------
# Check services
# ------------------------------------------------------------

check_services() {
    section "SERVIÇOS"

    local services=(
        docker
        ssh
        unattended-upgrades
    )

    local service
    for service in "${services[@]}"; do
        if systemctl list-unit-files 2>/dev/null | grep -q "^${service}"; then
            if systemctl is-active --quiet "$service" 2>/dev/null; then
                success "$service: active"
            else
                warning "$service: $(systemctl is-active "$service" 2>/dev/null || echo inactive)"
            fi
        else
            warning "$service.service não encontrado."
        fi
    done

    echo
    info "Serviços com falhas:"

    local failed_services
    failed_services="$(systemctl --failed --no-legend 2>/dev/null || true)"

    if [[ -z "$failed_services" ]]; then
        success "Nenhum serviço failed."
    else
        echo "$failed_services"
        warning "Existem serviços em estado failed."
    fi
}

# ------------------------------------------------------------
# Check unattended-upgrades
# ------------------------------------------------------------

check_unattended() {
    section "UNATTENDED-UPGRADES"

    if systemctl list-unit-files 2>/dev/null | grep -q '^unattended-upgrades.service'; then
        systemctl status unattended-upgrades --no-pager 2>/dev/null || true
    else
        warning "Serviço unattended-upgrades não encontrado."
    fi

    echo

    if [[ -f /var/log/unattended-upgrades/unattended-upgrades.log ]]; then
        echo "Últimas linhas do log:"
        sudo tail -50 /var/log/unattended-upgrades/unattended-upgrades.log 2>/dev/null || true
    else
        warning "Log do unattended-upgrades não encontrado."
    fi
}

# ------------------------------------------------------------
# Cleanup system
# ------------------------------------------------------------

cleanup_system() {
    section "LIMPEZA DO SISTEMA"

    echo "Antes da limpeza:"
    df -h / 2>/dev/null || true

    echo

    if [[ "${AUTO_CLEAN:-false}" == "true" ]] || confirm "Executar apt clean?"; then
        sudo apt-get clean 2>/dev/null || true
        success "Cache APT limpo."
    fi

    if [[ "${AUTO_AUTOREMOVE:-false}" == "true" ]] || confirm "Executar apt autoremove?"; then
        sudo apt-get autoremove -y 2>/dev/null || true
        success "Pacotes órfãos removidos."
    fi

    echo
    echo "Depois da limpeza:"
    df -h / 2>/dev/null || true
}

# ------------------------------------------------------------
# Show last log
# ------------------------------------------------------------

show_last_log() {
    section "ÚLTIMO LOG"

    local last_log
    last_log="$(find "$LOG_DIR" -type f -name 'maintenance_*.log' 2>/dev/null | sort -r | head -n 1)"

    if [[ -z "$last_log" || ! -f "$last_log" ]]; then
        warning "Nenhum arquivo de log encontrado em $LOG_DIR."
        return 0
    fi

    echo "Arquivo: $last_log"
    echo
    tail -n 100 "$last_log"
}

# ------------------------------------------------------------
# Get root disk usage percentage
# ------------------------------------------------------------

get_root_disk_usage() {
    df -P / 2>/dev/null | awk 'NR==2 {print $5}' | tr -d '%' || echo "0"
}

# ------------------------------------------------------------
# Get memory usage percentage
# ------------------------------------------------------------

get_memory_usage() {
    free 2>/dev/null | awk '/Mem:/ {
        if ($2 > 0) {
            printf "%.0f", (($2-$7)/$2)*100
        }
    }' || echo "0"
}