# Server Maintenance

Ferramenta CLI e interativa para manutenção, verificação, atualização e backup de servidores Ubuntu executando Docker e Coolify.

---

## 🎯 Funcionalidades

- **Diagnóstico do Sistema**: Informações de OS, kernel, uptime, load average, processos, memória e disco.
- **Gerenciamento APT**: Verificação e aplicação de atualizações gerais e de segurança (Noble, Jammy, Focal, Debian).
- **Docker & Coolify**: Status dos serviços, integridade de containers (`healthy`/`unhealthy`/`restarting`) e monitoramento de containers críticos.
- **Rotina de Manutenção Completa (8 etapas)**:
  1. Pré-checks do sistema
  2. Atualização dos índices APT
  3. Identificação de atualizações pendentes
  4. Upgrade seguro de pacotes
  5. Verificação de integridade e dependências (`dpkg --audit`, `apt-get -f install`)
  6. Limpeza de cache e pacotes órfãos (`autoremove`, `autoclean`)
  7. Verificação dos serviços Docker e containers
  8. Resumo executivo da manutenção
- **Backup de Configurações**: Compactação (`.tar.gz`) de arquivos críticos (`/etc/docker`, `/etc/nginx`, Coolify e configs locais) com rotação automática.
- **Gerenciamento de Reboot**: Detecção de pendências de reboot do kernel/pacotes e reinicialização assistida e segura.
- **Controle de Concorrência & Logs**: Lock exclusivo via `/tmp/server-maintenance.lock` e rotação configurável de logs.
- **Suporte a CLI e Cron**: Execução com flags não-interativas (`--non-interactive`, `--full`, `--check`, etc.).

---

## 🚀 Instalação

Clone o repositório no servidor e execute o script de instalação:

```bash
git clone <URL_DO_REPOSITORIO> server-maintenance
cd server-maintenance
./install.sh
```

---

## 💻 Uso

### Modo Interativo (Menu)

Execute sem argumentos para abrir o menu interativo:

```bash
./maintenance.sh
```

### Modo Linha de Comando (CLI & Cron)

Você pode passar flags diretamente:

```bash
# Executar verificação geral do servidor
./maintenance.sh --check

# Verificar o serviço e containers Docker/Coolify
./maintenance.sh --docker

# Executar limpeza de containers parados e imagens não utilizadas no Docker
./maintenance.sh --docker-clean

# Executar manutenção completa
./maintenance.sh --full

# Executar manutenção completa de forma não interativa (ideal para Cron)
./maintenance.sh --full --non-interactive

# Verificar e aplicar atualizações de segurança
./maintenance.sh --security

# Gerar backup das configurações
./maintenance.sh --backup

# Listar backups existentes
./maintenance.sh --list-backups

# Exibir ajuda e todas as opções
./maintenance.sh --help
```

---

## 🧪 Testes Automatizados

Para executar toda a suíte de testes:

```bash
bash tests/run_tests.sh
```

---

## 📂 Estrutura do Projeto

```text
├── bin/
│   └── server-maintenance    # Binário executável do CLI
├── config/
│   └── maintenance.conf      # Arquivo de configuração
├── lib/
│   ├── apt.sh                # Módulo de gerenciamento APT
│   ├── backup.sh             # Módulo de backup e rotação
│   ├── checks.sh             # Módulo de verificações detalhadas
│   ├── colors.sh             # Definição de cores ANSI para terminal
│   ├── common.sh             # Utilitários compartilhados, lock e helpers
│   ├── docker.sh             # Módulo de monitoramento Docker/Coolify
│   ├── logging.sh            # Sistema de logs com timestamps e níveis
│   ├── reboot.sh             # Módulo de verificação e controle de reboot
│   ├── report.sh             # Relatórios e rotina de manutenção completa
│   └── system.sh             # Métricas de sistema, disco, memória e serviços
├── tests/
│   ├── run_tests.sh          # Test runner geral
│   ├── test_helper.sh        # Asserções e setup do ambiente de testes
│   ├── test_apt.sh
│   ├── test_backup.sh
│   ├── test_checks.sh
│   ├── test_common.sh
│   ├── test_docker.sh
│   ├── test_reboot.sh
│   ├── test_report.sh
│   └── test_system.sh
├── config.env                # Configuração na raiz
├── install.sh                # Script de instalação e ajuste de permissões
├── maintenance.sh            # Entrypoint principal na raiz
└── VERSION                   # Versão do projeto
```