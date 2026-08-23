#!/usr/bin/env bash

# ============================================================
# SERVER MAINTENANCE - APT MODULE
# ============================================================

set -o pipefail

# ------------------------------------------------------------
# Check for available updates
# ------------------------------------------------------------

check_apt_updates() {
    section "VERIFICAÇÃO DE ATUALIZAÇÕES"

    info "Atualizando índices do APT..."

    if ! sudo apt-get update; then
        error "apt-get update falhou."
        return 1
    fi

    echo

    local count
    count="$(apt list --upgradable 2>/dev/null | grep -c '/.*upgradable' || true)"

    if [[ "$count" -eq 0 ]]; then
        success "Nenhuma atualização disponível."
        return 0
    fi

    warning "${count} pacote(s) disponível(is) para atualização."

    echo
    apt list --upgradable 2>/dev/null

    echo
    info "Simulação do upgrade:"

    sudo apt-get --just-print "${APT_UPGRADE_MODE:-upgrade}"

    return 0
}

# ------------------------------------------------------------
# Upgrade packages
# ------------------------------------------------------------

update_apt_packages() {
    section "ATUALIZAÇÃO DE PACOTES"

    info "Executando apt-get update..."

    if ! sudo apt-get update; then
        error "apt-get update falhou."
        return 1
    fi

    echo

    local count
    count="$(apt list --upgradable 2>/dev/null | grep -c '/.*upgradable' || true)"

    if [[ "$count" -eq 0 ]]; then
        success "Nenhuma atualização disponível."
        return 0
    fi

    warning "Atualizações disponíveis:"
    apt list --upgradable 2>/dev/null

    echo
    info "Simulação do upgrade:"
    sudo apt-get --just-print "${APT_UPGRADE_MODE:-upgrade}"

    echo

    if [[ "${REQUIRE_CONFIRMATION_FOR_UPDATES:-true}" == "true" ]]; then
        if ! confirm "Deseja instalar essas atualizações?"; then
            warning "Atualização cancelada pelo usuário."
            return 0
        fi
    fi

    echo
    info "Iniciando atualização (${APT_UPGRADE_MODE:-upgrade})..."

    if [[ "${APT_NONINTERACTIVE:-false}" == "true" ]]; then
        if ! sudo DEBIAN_FRONTEND=noninteractive apt-get "${APT_UPGRADE_MODE:-upgrade}" -y; then
            error "A atualização falhou."
            return 1
        fi
    else
        if ! sudo apt-get "${APT_UPGRADE_MODE:-upgrade}"; then
            error "A atualização falhou."
            return 1
        fi
    fi

    echo
    success "Pacotes atualizados."

    check_post_update_status

    return 0
}

# ------------------------------------------------------------
# Post-update status check
# ------------------------------------------------------------

check_post_update_status() {
    section "STATUS PÓS-ATUALIZAÇÃO"

    echo "Pacotes pendentes:"
    if apt list --upgradable 2>/dev/null | grep -q '/.*upgradable'; then
        warning "Ainda existem pacotes para atualizar."
        apt list --upgradable 2>/dev/null
    else
        success "Nenhum pacote pendente."
    fi

    echo

    echo "dpkg audit:"
    if dpkg --audit 2>/dev/null; then
        success "dpkg está consistente."
    else
        warning "O dpkg reportou problemas."
    fi

    echo

    check_reboot_status
}

# ------------------------------------------------------------
# Security updates
# ------------------------------------------------------------

security_updates() {
    section "ATUALIZAÇÕES DE SEGURANÇA"

    sudo apt-get update || {
        error "apt-get update falhou."
        return 1
    }

    echo
    info "Pacotes de segurança disponíveis:"

    local security_packages
    security_packages="$(
        apt list --upgradable 2>/dev/null |
        grep -Ei '-(security|sec)|security' || true
    )"

    if [[ -z "$security_packages" ]]; then
        success "Nenhuma atualização de segurança identificada."
        return 0
    fi

    echo "$security_packages"

    echo

    if [[ "${REQUIRE_CONFIRMATION_FOR_UPDATES:-true}" == "true" ]]; then
        if ! confirm "Deseja atualizar os pacotes de segurança disponíveis?"; then
            warning "Atualização cancelada."
            return 0
        fi
    fi

    if [[ "${APT_NONINTERACTIVE:-false}" == "true" ]]; then
        sudo DEBIAN_FRONTEND=noninteractive apt-get upgrade -y
    else
        sudo apt-get upgrade
    fi

    check_post_update_status
}