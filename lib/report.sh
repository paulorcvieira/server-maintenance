#!/usr/bin/env bash

# ============================================================
# SERVER MAINTENANCE - REPORT MODULE
# ============================================================

set -o pipefail

# ------------------------------------------------------------
# Full maintenance execution
# ------------------------------------------------------------

full_maintenance() {
    clear
    print_header "MANUTENÇÃO COMPLETA"

    info "Iniciando manutenção completa do servidor..."
    echo

    # 1. Pré-checks
    step "1/8 - Verificando estado inicial"
    check_root
    check_os
    check_disk_space
    check_memory
    check_load
    check_docker
    check_apt
    echo

    # 2. Atualizar índices APT
    step "2/8 - Atualizando índices APT"
    if sudo apt-get update; then
        success "Índices APT atualizados."
    else
        error "Falha ao atualizar os índices APT."
        show_final_summary "FAILED"
        return 1
    fi
    echo

    # 3. Verificar atualizações
    step "3/8 - Verificando atualizações disponíveis"
    local upgrade_count
    upgrade_count="$(apt list --upgradable 2>/dev/null | grep -c '/.*upgradable' || true)"

    if [[ "$upgrade_count" -eq 0 ]]; then
        success "Nenhuma atualização pendente."
    else
        info "Atualizações encontradas: $upgrade_count"
        apt list --upgradable 2>/dev/null || true
    fi
    echo

    # 4. Atualizar pacotes
    step "4/8 - Atualizando pacotes"
    if sudo DEBIAN_FRONTEND=noninteractive apt-get upgrade -y; then
        success "Pacotes atualizados com sucesso."
    else
        error "Falha durante a atualização dos pacotes."
        show_final_summary "FAILED"
        return 1
    fi
    echo

    # 5. Integridade do sistema
    step "5/8 - Verificando integridade do sistema"
    if dpkg --audit 2>/dev/null; then
        success "dpkg não reportou problemas."
    else
        error "dpkg reportou problemas."
        show_final_summary "FAILED"
        return 1
    fi
    echo

    if sudo apt-get -f install -y; then
        success "Dependências verificadas."
    else
        error "Falha ao corrigir dependências."
        show_final_summary "FAILED"
        return 1
    fi
    echo

    # 6. Limpeza
    step "6/8 - Limpando pacotes desnecessários"
    if sudo apt-get autoremove -y; then
        success "Autoremove concluído."
    else
        warning "Não foi possível concluir o autoremove."
    fi

    if sudo apt-get autoclean -y; then
        success "Cache APT limpo."
    else
        warning "Não foi possível limpar completamente o cache APT."
    fi
    echo

    # 7. Verificar Docker
    step "7/8 - Verificando Docker e containers"
    if systemctl is-active --quiet docker 2>/dev/null; then
        success "Docker está ativo."
    else
        error "Docker não está ativo."
        show_final_summary "FAILED"
        return 1
    fi

    if docker ps >/dev/null 2>&1; then
        success "Docker está respondendo."
        echo
        docker ps --format 'table {{.Names}}\t{{.Status}}' 2>/dev/null || true
    else
        error "Não foi possível consultar os containers Docker."
        show_final_summary "FAILED"
        return 1
    fi
    echo

    # 8. Verificação final
    step "8/8 - Executando verificações finais"
    local final_status="SUCCESS"

    if apt list --upgradable 2>/dev/null | grep -q '/.*upgradable'; then
        warning "Ainda existem pacotes pendentes."
        final_status="WARNING"
    else
        success "Nenhum pacote pendente."
    fi

    if dpkg --audit 2>/dev/null | grep -q .; then
        warning "dpkg ainda reporta problemas."
        final_status="WARNING"
    else
        success "dpkg está consistente."
    fi

    if [[ -f /var/run/reboot-required ]]; then
        warning "REBOOT NECESSÁRIO."
        final_status="REBOOT_REQUIRED"
    else
        success "Nenhum reboot necessário."
    fi
    echo

    show_final_summary "$final_status"

    if [[ "$final_status" == "FAILED" ]]; then
        return 1
    fi
    return 0
}

# ------------------------------------------------------------
# Show final maintenance summary
# ------------------------------------------------------------

show_final_summary() {
    local status="${1:-SUCCESS}"

    echo
    print_separator
    print_header "RESUMO DA MANUTENÇÃO"
    print_separator
    echo

    echo "Servidor:"
    echo "  Hostname : $(get_hostname)"
    echo "  Usuário  : $(whoami)"
    echo "  OS       : $(get_os)"
    echo "  Kernel   : $(get_kernel)"
    echo

    echo "APT:"
    local pending_updates
    pending_updates="$(apt list --upgradable 2>/dev/null | grep -c '/.*upgradable' || true)"

    echo "  Atualizações pendentes: $pending_updates"
    if [[ "$pending_updates" -eq 0 ]]; then
        echo "  Status: OK"
    else
        echo "  Status: ATENÇÃO"
    fi
    echo

    echo "Pacotes:"
    if dpkg --audit 2>/dev/null | grep -q .; then
        echo "  dpkg: ATENÇÃO"
    else
        echo "  dpkg: OK"
    fi
    echo

    echo "Docker:"
    if systemctl is-active --quiet docker 2>/dev/null; then
        echo "  Serviço: ATIVO"
    else
        echo "  Serviço: INATIVO"
    fi

    local container_count
    container_count="$(docker ps -q 2>/dev/null | wc -l || echo 0)"
    echo "  Containers ativos: $container_count"
    echo

    echo "Kernel:"
    echo "  $(get_kernel)"
    echo

    if [[ -f /var/run/reboot-required ]]; then
        echo "  REBOOT: NECESSÁRIO"
    else
        echo "  REBOOT: NÃO NECESSÁRIO"
    fi
    echo

    print_separator

    case "$status" in
        SUCCESS)
            print_success "MANUTENÇÃO CONCLUÍDA COM SUCESSO"
            ;;
        WARNING)
            print_warning "MANUTENÇÃO CONCLUÍDA COM AVISOS"
            ;;
        REBOOT_REQUIRED)
            print_warning "MANUTENÇÃO CONCLUÍDA — REBOOT NECESSÁRIO"
            ;;
        FAILED)
            print_error "MANUTENÇÃO CONCLUÍDA COM FALHAS"
            ;;
        *)
            print_warning "STATUS DESCONHECIDO"
            ;;
    esac

    print_separator
    echo
}

# ------------------------------------------------------------
# Print header using colors
# ------------------------------------------------------------

print_header() {
    local title="$1"

    echo -e "${BLUE}============================================================${RESET}"
    echo -e "${WHITE} ${title}${RESET}"
    echo -e "${BLUE}============================================================${RESET}"
    echo
}

# ------------------------------------------------------------
# Print separator
# ------------------------------------------------------------

print_separator() {
    echo "------------------------------------------------------------"
}

# ------------------------------------------------------------
# Print success message
# ------------------------------------------------------------

print_success() {
    local message="$1"
    echo -e "${GREEN}[OK]${RESET} ${message}"
}

# ------------------------------------------------------------
# Print warning message
# ------------------------------------------------------------

print_warning() {
    local message="$1"
    echo -e "${YELLOW}[WARN]${RESET} ${message}"
}

# ------------------------------------------------------------
# Print error message
# ------------------------------------------------------------

print_error() {
    local message="$1"
    echo -e "${RED}[ERROR]${RESET} ${message}"
}