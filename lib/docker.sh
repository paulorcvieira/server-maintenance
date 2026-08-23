#!/usr/bin/env bash

# ============================================================
# SERVER MAINTENANCE - DOCKER MODULE
# ============================================================

set -o pipefail

# ------------------------------------------------------------
# Check Docker status and containers
# ------------------------------------------------------------

check_docker() {
    section "DOCKER / COOLIFY"

    if ! command -v docker >/dev/null 2>&1; then
        error "Docker não está instalado."
        return 1
    fi

    echo "Docker:"
    docker --version 2>/dev/null || true

    echo
    echo "Docker Compose:"
    docker compose version 2>/dev/null || docker-compose --version 2>/dev/null || warning "Docker Compose não encontrado."

    echo
    echo "containerd:"
    if command -v containerd >/dev/null 2>&1; then
        containerd --version 2>/dev/null || true
    else
        warning "containerd não encontrado no PATH."
    fi

    echo
    echo "Serviço Docker:"
    if systemctl is-active --quiet docker 2>/dev/null; then
        success "docker.service está ativo."
    else
        error "docker.service NÃO está ativo."
    fi

    echo
    echo "Containers:"
    docker ps --format 'table {{.Names}}\t{{.Status}}' 2>/dev/null || true

    echo
    local unhealthy
    unhealthy="$(docker ps --filter "health=unhealthy" --format '{{.Names}}' 2>/dev/null || true)"

    if [[ -n "$unhealthy" ]]; then
        error "Containers unhealthy:"
        echo "$unhealthy"
    else
        success "Nenhum container unhealthy."
    fi

    echo
    local restarting
    restarting="$(docker ps --filter "status=restarting" --format '{{.Names}}' 2>/dev/null || true)"

    if [[ -n "$restarting" ]]; then
        error "Containers reiniciando:"
        echo "$restarting"
    else
        success "Nenhum container em loop de restart."
    fi
}

# ------------------------------------------------------------
# Check critical containers
# ------------------------------------------------------------

check_critical_containers() {
    section "CONTAINERS CRÍTICOS"

    if [[ -z "${CRITICAL_CONTAINERS:-}" ]]; then
        warning "Nenhum container crítico configurado."
        return 0
    fi

    local container
    local failed=0

    for container in $CRITICAL_CONTAINERS; do
        if docker ps --format '{{.Names}}' 2>/dev/null | grep -Fxq "$container"; then
            success "$container está em execução."
        else
            error "$container NÃO está em execução."
            failed=1
        fi
    done

    return "$failed"
}

# ------------------------------------------------------------
# Docker Cleanup
# ------------------------------------------------------------

docker_cleanup() {
    section "LIMPEZA DO DOCKER"

    if ! command -v docker >/dev/null 2>&1; then
        error "Docker não está instalado."
        return 1
    fi

    info "Uso de disco do Docker antes da limpeza:"
    docker system df 2>/dev/null || true
    echo

    if confirm "Deseja remover containers parados, redes não utilizadas e imagens dangling?"; then
        info "Executando limpeza de objetos não utilizados (docker system prune)..."
        docker system prune -f 2>/dev/null || true
        success "Limpeza do Docker concluída com sucesso."
    else
        warning "Limpeza do Docker cancelada pelo usuário."
    fi

    echo
    info "Uso de disco do Docker após limpeza:"
    docker system df 2>/dev/null || true
}