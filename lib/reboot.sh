#!/usr/bin/env bash

# ============================================================
# SERVER MAINTENANCE - REBOOT MODULE
# ============================================================

set -o pipefail

# ------------------------------------------------------------
# Check if reboot is required
# ------------------------------------------------------------

reboot_required() {
    [[ -f /var/run/reboot-required ]]
}

# ------------------------------------------------------------
# Show reboot reason
# ------------------------------------------------------------

show_reboot_reason() {
    if [[ -f /var/run/reboot-required.pkgs ]]; then
        cat /var/run/reboot-required.pkgs
    else
        echo "Motivo específico não informado pelo sistema."
    fi
}

# ------------------------------------------------------------
# Check reboot status and print message
# ------------------------------------------------------------

check_reboot_status() {
    section "STATUS DE REBOOT"

    if reboot_required; then
        error "REBOOT NECESSÁRIO."
        echo
        echo "Pacotes que solicitaram reboot:"
        show_reboot_reason
        return 1
    fi

    success "Nenhum reboot é necessário."
    return 0
}

# ------------------------------------------------------------
# Reboot the server
# ------------------------------------------------------------

reboot_server() {
    section "REINICIALIZAÇÃO DO SERVIDOR"

    if [[ "${ALLOW_REBOOT:-true}" != "true" ]]; then
        error "Reboot está desabilitado na configuração (ALLOW_REBOOT=false)."
        return 1
    fi

    require_sudo || return 1

    echo "Hostname : $(get_hostname)"
    echo "Kernel   : $(get_kernel)"
    echo "Uptime   : $(get_uptime)"
    echo

    if reboot_required; then
        warning "O sistema informou que um reboot é necessário."
        echo
        echo "Pacotes que solicitaram o reboot:"
        show_reboot_reason
    else
        warning "O sistema NÃO informou necessidade de reboot."
        echo
        echo "Um reboot manual será executado somente se você confirmar."
    fi

    echo
    echo "Antes do reboot:"
    echo

    info "Docker:"
    systemctl is-active docker 2>/dev/null || true

    echo
    info "Containers:"
    docker ps --format 'table {{.Names}}\t{{.Status}}' 2>/dev/null || true

    echo
    warning "ATENÇÃO:"
    echo "O servidor ficará temporariamente indisponível."
    echo "Todos os containers serão interrompidos durante o reboot."
    echo "O Docker deverá iniciar novamente após o boot."
    echo

    if [[ "${REQUIRE_CONFIRMATION_FOR_REBOOT:-true}" == "true" ]]; then
        if ! confirm "CONFIRMA o reboot do servidor?"; then
            warning "Reboot cancelado pelo usuário."
            return 0
        fi
    fi

    echo
    warning "Reiniciando servidor em 5 segundos..."

    for i in 5 4 3 2 1; do
        echo "$i..."
        sleep 1
    done

    info "Executando reboot..."
    sudo systemctl reboot
}