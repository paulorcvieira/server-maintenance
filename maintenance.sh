#!/usr/bin/env bash

# ============================================================
# SERVER MAINTENANCE
#
# Interactive & CLI maintenance tool for Ubuntu + Docker + Coolify
# ============================================================

set -o pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Source all modules
# shellcheck source=/dev/null
source "${SCRIPT_DIR}/lib/colors.sh"
# shellcheck source=/dev/null
source "${SCRIPT_DIR}/lib/logging.sh"
# shellcheck source=/dev/null
source "${SCRIPT_DIR}/lib/common.sh"
# shellcheck source=/dev/null
source "${SCRIPT_DIR}/lib/apt.sh"
# shellcheck source=/dev/null
source "${SCRIPT_DIR}/lib/docker.sh"
# shellcheck source=/dev/null
source "${SCRIPT_DIR}/lib/system.sh"
# shellcheck source=/dev/null
source "${SCRIPT_DIR}/lib/reboot.sh"
# shellcheck source=/dev/null
source "${SCRIPT_DIR}/lib/report.sh"
# shellcheck source=/dev/null
source "${SCRIPT_DIR}/lib/backup.sh"
# shellcheck source=/dev/null
source "${SCRIPT_DIR}/lib/checks.sh"

# ------------------------------------------------------------
# Header
# ------------------------------------------------------------

show_header() {
    clear

    echo -e "${BLUE}============================================================${RESET}"
    echo -e "${WHITE} ${SERVER_MAINTENANCE_NAME:-SERVER MAINTENANCE}${RESET}"
    echo -e "${BLUE}============================================================${RESET}"
    echo
    echo "Servidor : $(get_hostname)"
    echo "Sistema  : $(get_os)"
    echo "Kernel   : $(get_kernel)"
    echo "Uptime   : $(get_uptime)"
    echo "Usuário  : $(whoami)"
    echo "Versão   : ${VERSION}"
    echo
}

# ------------------------------------------------------------
# Usage / Help
# ------------------------------------------------------------

show_help() {
    echo -e "${BOLD}Uso:${RESET} $(basename "$0") [opção]"
    echo
    echo "Opções disponíveis:"
    echo "  -h, --help             Exibe esta mensagem de ajuda"
    echo "  -v, --version          Exibe a versão do sistema"
    echo "  --check                Verifica o estado geral do servidor"
    echo "  --updates              Verifica pacotes pendentes de atualização"
    echo "  --upgrade              Executa atualização de pacotes APT"
    echo "  --security             Executa apenas atualizações de segurança"
    echo "  --docker               Verifica o serviço e containers Docker/Coolify"
    echo "  --docker-clean         Executa limpeza de containers parados e imagens dangling"
    echo "  --full                 Executa a rotina completa de manutenção (8 etapas)"
    echo "  --clean                Executa limpeza do cache APT e pacotes órfãos"
    echo "  --backup               Executa backup compactado das configurações"
    echo "  --list-backups         Lista os backups existentes"
    echo "  --reboot-check         Verifica se é necessário reiniciar o servidor"
    echo "  --non-interactive      Desativa prompts interativos (ideal para cron)"
    echo
    echo "Se nenhuma opção for informada, o menu interativo será iniciado."
}

# ------------------------------------------------------------
# Menu
# ------------------------------------------------------------

show_menu() {
    echo
    separator

    echo " 1) Verificar sistema"
    echo " 2) Verificar atualizações"
    echo " 3) Atualizar pacotes"
    echo " 4) Atualizar somente segurança"
    echo " 5) Verificar Docker"
    echo " 6) Verificar containers críticos"
    echo " 7) Limpeza do Docker (prune)"
    echo " 8) Verificar serviços"
    echo " 9) Verificar disco e memória"
    echo "10) Verificar unattended-upgrades"
    echo "11) Verificar necessidade de reboot"
    echo "12) Executar manutenção completa"
    echo "13) Limpeza do sistema (APT)"
    echo "14) Reiniciar servidor"
    echo "15) Informações detalhadas do sistema"
    echo "16) Ver último log"
    echo "17) Fazer backup de configurações"
    echo "18) Listar backups existentes"
    echo
    echo " 0) Sair"

    separator
    echo
}

# ------------------------------------------------------------
# Main interactive loop
# ------------------------------------------------------------

run_interactive() {
    acquire_lock || exit 1
    cleanup_old_logs
    require_sudo || exit 1

    while true; do
        show_header
        show_menu

        read -r -p "Escolha uma opção: " choice

        case "$choice" in
            1)
                check_server
                ;;
            2)
                check_apt_updates
                ;;
            3)
                update_apt_packages
                ;;
            4)
                security_updates
                ;;
            5)
                check_docker
                ;;
            6)
                check_critical_containers
                ;;
            7)
                docker_cleanup
                ;;
            8)
                check_services
                ;;
            9)
                check_resources
                ;;
            10)
                check_unattended
                ;;
            11)
                check_reboot_status
                ;;
            12)
                full_maintenance
                ;;
            13)
                cleanup_system
                ;;
            14)
                reboot_server
                ;;
            15)
                show_system_info
                ;;
            16)
                show_last_log
                ;;
            17)
                backup_system
                ;;
            18)
                list_backups
                ;;
            0)
                echo
                success "Saindo."
                exit 0
                ;;
            *)
                warning "Opção inválida."
                ;;
        esac

        echo
        read -r -p "Pressione ENTER para continuar..." _
    done
}

# ------------------------------------------------------------
# CLI Dispatcher
# ------------------------------------------------------------

dispatch_cli() {
    # Check for help/version flags first without acquiring lock or requesting sudo
    for arg in "$@"; do
        case "$arg" in
            -h|--help)
                show_help
                exit 0
                ;;
            -v|--version)
                echo "Server Maintenance v${VERSION}"
                exit 0
                ;;
            --list-backups)
                list_backups
                exit 0
                ;;
        esac
    done

    # Process options
    while [[ $# -gt 0 ]]; do
        case "$1" in
            --non-interactive)
                export APT_NONINTERACTIVE=true
                shift
                ;;
            --check)
                check_server
                exit $?
                ;;
            --updates)
                acquire_lock || exit 1
                check_apt_updates
                exit $?
                ;;
            --upgrade)
                acquire_lock || exit 1
                require_sudo || exit 1
                update_apt_packages
                exit $?
                ;;
            --security)
                acquire_lock || exit 1
                require_sudo || exit 1
                security_updates
                exit $?
                ;;
            --docker)
                check_docker
                exit $?
                ;;
            --docker-clean)
                acquire_lock || exit 1
                docker_cleanup
                exit $?
                ;;
            --full)
                acquire_lock || exit 1
                require_sudo || exit 1
                full_maintenance
                exit $?
                ;;
            --clean)
                acquire_lock || exit 1
                require_sudo || exit 1
                cleanup_system
                exit $?
                ;;
            --backup)
                acquire_lock || exit 1
                backup_system
                exit $?
                ;;
            --reboot-check)
                check_reboot_status
                exit $?
                ;;
            *)
                error "Opção desconhecida: $1"
                show_help
                exit 1
                ;;
        esac
    done

    run_interactive
}

if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
    dispatch_cli "$@"
fi