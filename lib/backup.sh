#!/usr/bin/env bash

# ============================================================
# SERVER MAINTENANCE - BACKUP MODULE
# ============================================================

set -o pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

BACKUP_DIR="${BACKUP_DIR:-${SCRIPT_DIR}/backups}"
KEEP_BACKUPS_DAYS="${KEEP_BACKUPS_DAYS:-14}"
BACKUP_TARGETS="${BACKUP_TARGETS:-/etc/nginx /etc/docker /etc/environment /data/coolify/source /data/coolify/ssh}"

# ------------------------------------------------------------
# Execute system configuration backup
# ------------------------------------------------------------

backup_system() {
    section "BACKUP DE CONFIGURAÇÕES DO SISTEMA"

    mkdir -p "$BACKUP_DIR" 2>/dev/null || true

    if [[ ! -d "$BACKUP_DIR" ]]; then
        error "Não foi possível criar o diretório de backups: $BACKUP_DIR"
        return 1
    fi

    info "Iniciando backup de configurações críticas..."

    local existing_targets=()

    # Targets configurados
    for target in $BACKUP_TARGETS; do
        if [[ -e "$target" ]]; then
            existing_targets+=("$target")
            info "  + Incluindo: $target"
        fi
    done

    # Incluir configurações do próprio server-maintenance
    if [[ -f "${SCRIPT_DIR}/config.env" ]]; then
        existing_targets+=("${SCRIPT_DIR}/config.env")
    fi
    if [[ -d "${SCRIPT_DIR}/config" ]]; then
        existing_targets+=("${SCRIPT_DIR}/config")
    fi

    if [[ "${#existing_targets[@]}" -eq 0 ]]; then
        warning "Nenhum diretório ou arquivo configurado para backup foi encontrado."
        return 0
    fi

    local timestamp
    timestamp="$(date '+%Y-%m-%d_%H-%M-%S')"
    local archive_name="backup_configs_${timestamp}.tar.gz"
    local archive_path="${BACKUP_DIR}/${archive_name}"

    info "Criando arquivo compactado: ${archive_name}"

    local tar_cmd=(tar)
    if [[ "$EUID" -ne 0 ]] && command -v sudo >/dev/null 2>&1 && sudo -n true 2>/dev/null; then
        tar_cmd=(sudo tar)
    fi

    if "${tar_cmd[@]}" -czf "$archive_path" --warning=no-file-changed "${existing_targets[@]}" 2>/dev/null || \
       "${tar_cmd[@]}" -czf "$archive_path" "${existing_targets[@]}" 2>/dev/null || \
       tar -czf "$archive_path" "${existing_targets[@]}" 2>/dev/null; then

        local size
        size="$(du -h "$archive_path" 2>/dev/null | awk '{print $1}')"
        success "Backup criado com sucesso!"
        echo "  Arquivo : $archive_path"
        echo "  Tamanho : ${size:-desconhecido}"
        echo "  Data    : $(date '+%Y-%m-%d %H:%M:%S')"
    else
        error "Falha ao criar o arquivo de backup."
        return 1
    fi

    cleanup_old_backups
    return 0
}

# ------------------------------------------------------------
# List existing backups
# ------------------------------------------------------------

list_backups() {
    section "BACKUPS DISPONÍVEIS"

    if [[ ! -d "$BACKUP_DIR" ]]; then
        warning "Diretório de backups não existe: $BACKUP_DIR"
        return 0
    fi

    local count
    count="$(find "$BACKUP_DIR" -maxdepth 1 -type f -name 'backup_*.tar.gz' 2>/dev/null | wc -l || echo 0)"

    if [[ "$count" -eq 0 ]]; then
        info "Nenhum backup encontrado em $BACKUP_DIR."
        return 0
    fi

    echo "Total de backups: $count (armazenados em $BACKUP_DIR)"
    echo
    printf "%-35s %-12s %-20s\n" "ARQUIVO" "TAMANHO" "DATA"
    separator

    find "$BACKUP_DIR" -maxdepth 1 -type f -name 'backup_*.tar.gz' 2>/dev/null | sort -r | while read -r file; do
        local fname
        fname="$(basename "$file")"
        local fsize
        fsize="$(du -h "$file" 2>/dev/null | awk '{print $1}')"
        local fdate
        fdate="$(date -r "$file" '+%Y-%m-%d %H:%M:%S' 2>/dev/null || echo "N/A")"
        printf "%-35s %-12s %-20s\n" "$fname" "$fsize" "$fdate"
    done

    echo
    return 0
}

# ------------------------------------------------------------
# Verify backup integrity
# ------------------------------------------------------------

verify_backup() {
    local archive_path="$1"
    if [[ -z "$archive_path" || ! -f "$archive_path" ]]; then
        error "Arquivo de backup não encontrado: $archive_path"
        return 1
    fi

    info "Verificando integridade de $(basename "$archive_path")..."
    if tar -tzf "$archive_path" >/dev/null 2>&1; then
        success "Arquivo íntegro e legível."
        return 0
    else
        error "Arquivo corrompido ou formato inválido."
        return 1
    fi
}

# ------------------------------------------------------------
# Cleanup old backups
# ------------------------------------------------------------

cleanup_old_backups() {
    if [[ -d "$BACKUP_DIR" ]]; then
        local removed
        removed="$(find "$BACKUP_DIR" -maxdepth 1 -type f -name 'backup_*.tar.gz' -mtime +"${KEEP_BACKUPS_DAYS}" 2>/dev/null)"
        if [[ -n "$removed" ]]; then
            info "Removendo backups antigos (> ${KEEP_BACKUPS_DAYS} dias)..."
            find "$BACKUP_DIR" -maxdepth 1 -type f -name 'backup_*.tar.gz' -mtime +"${KEEP_BACKUPS_DAYS}" -delete 2>/dev/null || true
            success "Limpeza de backups concluída."
        fi
    fi
}