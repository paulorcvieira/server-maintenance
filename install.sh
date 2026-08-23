#!/usr/bin/env bash

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "============================================================"
echo " SERVER MAINTENANCE - INSTALL"
echo "============================================================"
echo

echo "Diretório:"
echo "$SCRIPT_DIR"
echo

if [[ "$(id -u)" -eq 0 ]]; then
    echo "AVISO: Executando como root. Recomenda-se executar como usuário comum com permissão de sudo."
fi

echo "[1/5] Criando diretórios..."

mkdir -p "$SCRIPT_DIR/lib"
mkdir -p "$SCRIPT_DIR/logs"
mkdir -p "$SCRIPT_DIR/bin"
mkdir -p "$SCRIPT_DIR/config"

echo "[2/5] Ajustando permissões..."

chmod 750 "$SCRIPT_DIR/maintenance.sh" 2>/dev/null || true
chmod 750 "$SCRIPT_DIR/install.sh" 2>/dev/null || true
chmod -R 750 "$SCRIPT_DIR/bin" 2>/dev/null || true
chmod -R 750 "$SCRIPT_DIR/lib" 2>/dev/null || true

echo "[3/5] Verificando comandos necessários..."

REQUIRED_COMMANDS=(
    bash
    sudo
    apt
    apt-get
    dpkg
    systemctl
    docker
    awk
    df
    free
)

for command in "${REQUIRED_COMMANDS[@]}"; do
    if command -v "$command" >/dev/null 2>&1; then
        echo "  OK: $command"
    else
        echo "  AVISO: $command não encontrado no PATH"
    fi
done

echo "[4/5] Validando configuração..."

if [[ ! -f "$SCRIPT_DIR/config.env" && ! -f "$SCRIPT_DIR/config/maintenance.conf" ]]; then
    echo "ERRO: Arquivo de configuração não encontrado."
    exit 1
fi

if [[ ! -f "$SCRIPT_DIR/lib/common.sh" ]]; then
    echo "ERRO: lib/common.sh não encontrado."
    exit 1
fi

if [[ ! -f "$SCRIPT_DIR/bin/server-maintenance" ]]; then
    echo "ERRO: bin/server-maintenance não encontrado."
    exit 1
fi

echo "  Configuração OK."

echo "[5/5] Testando sudo..."

if command -v sudo >/dev/null 2>&1; then
    sudo -v || true
fi

echo
echo "============================================================"
echo " INSTALAÇÃO CONCLUÍDA"
echo "============================================================"
echo
echo "Execute:"
echo
echo "  cd $SCRIPT_DIR"
echo "  ./maintenance.sh"
echo