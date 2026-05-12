#!/bin/bash
# This script setups my desktop environment on a new machine. It should be run from the root of the repository.

# Color codes
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[0;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Default values
FORCE=false
DOTFILES_PATH="."
TARGET_PATH="$HOME"
PACKAGE_FILE="./setup/packages.json"
DEBUG="2>&1"

# Parse command line arguments
while [[ $# -gt 0 ]]; do
    case $1 in
        -f|--force)
            FORCE=true
            shift
            ;;
        -d|--dotfiles)
            DOTFILES_PATH="$2"
            shift 2
            ;;
        -t|--target)
            TARGET_PATH="$2"
            shift 2
            ;;
        --debug)
            DEBUG=""
            shift
            ;;    
        *)
            PACKAGE_FILE="$1"
            shift
            ;;
    esac
done
# discover the linux distribution
if [ -f /etc/os-release ]; then
    . /etc/os-release
    DISTRO=$ID
    LIKE=$ID_LIKE
elif [ -f /etc/lsb-release ]; then
    . /etc/lsb-release
    DISTRO=$DISTRIB_ID
    LIKE=$DISTRIB_LIKE
else
    echo -e "${RED}Cannot determine Linux distribution. Exiting.${NC}"
    exit 1
fi

# set the package manager and install command based on the distribution

if [[ "$DISTRO" == "ubuntu" || "$LIKE" == *"debian"* ]]; then
    PKG_MANAGER="apt"
    PKG_INSTALL="sudo apt install -y"
    PKG_UPGRADE="sudo apt update && sudo apt upgrade -y && sudo apt autoremove -y"
elif [[ "$DISTRO" == "arch" || "$LIKE" == *"arch"* ]]; then
    PKG_MANAGER="paru"
    PKG_INSTALL="paru -S --noconfirm"
    PKG_UPGRADE="paru -Syu --noconfirm"
elif [[ "$DISTRO" == "fedora" || "$LIKE" == *"fedora"* ]]; then
    PKG_MANAGER="dnf"
    PKG_INSTALL="sudo dnf install -y"    
    PKG_UPGRADE="sudo dnf upgrade -y"
else
    echo -e "${RED}Unsupported Linux distribution: $DISTRO. Exiting.${NC}"
    exit 1
fi

# build final arrays using: general + distro-specific
mapfile -t PACKAGES < <(
    jq -r --arg distro "$DISTRO" '
        (.general.package + (.[$distro].package // []))[]
    ' "$PACKAGE_FILE"
)

mapfile -t SCRIPTS < <(
    jq -r --arg distro "$DISTRO" '
        (.general.scripts + (.[$distro].scripts // []))[]
    ' "$PACKAGE_FILE"
)

mapfile -t DOTFILES < <(
    jq -r --arg distro "$DISTRO" '
        (.general.dotfiles + (.[$distro].dotfiles // []))[]
    ' "$PACKAGE_FILE"
)

echo -e "${BLUE}Distro detectada:${NC} ${GREEN}$DISTRO${NC}"
echo -e "${BLUE}Gerenciador:${NC} ${GREEN}$PKG_MANAGER${NC}"

# Atualiza o sistema antes de instalar novos pacotes
echo -e "${GREEN}Atualizando o sistema...${NC}"
if `$PKG_UPGRADE`; then
    echo -e "${GREEN}✓ Sistema atualizado com sucesso${NC}"
else
    echo -e "${RED}✗ Falha ao atualizar o sistema${NC}"
fi

# Execute clean scripts if force flag is enabled
if [ "$FORCE" = true ]; then
    CLEAN_SCRIPTS=$(jq -r --arg distro "$DISTRO" '
        (.general.clean // [])[]
    ' "$PACKAGE_FILE")
    
    if [ -n "$CLEAN_SCRIPTS" ]; then
        echo -e "${YELLOW}Executando scripts de limpeza (clean)...${NC}"
        mapfile -t CLEAN_ARRAY < <(echo "$CLEAN_SCRIPTS")
        for script in "${CLEAN_ARRAY[@]}"; do
            echo -e "${YELLOW}  Executando: $script${NC}"
            if bash -c "$script"; then
                echo -e "${GREEN}    ✓ Concluído${NC}"
            else
                # Tenta com sudo se o primeiro comando falhar
                if sudo bash -c "$script"; then
                    echo -e "${GREEN}    ✓ Concluído (com sudo)${NC}"
                else
                    echo -e "${RED}    ✗ Falhou - pulando${NC}"
                fi
            fi
        done
    fi
fi

if (( ${#PACKAGES[@]} > 0 )); then
    echo -e "${GREEN}Instalando ${#PACKAGES[@]} pacotes...${NC}"
    if $PKG_INSTALL "${PACKAGES[@]}" | grep -q "no new privileges"; then
        echo -e "${RED}✗ Erro: sudo não pode ser executado neste ambiente${NC}"
    fi
fi

if (( ${#SCRIPTS[@]} > 0 )); then
    echo -e "${GREEN}Executando ${#SCRIPTS[@]} scripts...${NC}"
    for script in "${SCRIPTS[@]}"; do
        echo -e "${GREEN}  Executando: $script${NC}"
        if bash -c "$script"; then
            echo -e "${GREEN}    ✓ Concluído${NC}"
        else
            echo -e "${RED}    ✗ Falhou - pulando${NC}"
        fi
    done
fi

# configura os Dotfiles usando GNU Stow
if (( ${#DOTFILES[@]} > 0 )); then
    echo -e "${GREEN}Configurando ${#DOTFILES[@]} dotfiles...${NC}"
    for dotfile in "${DOTFILES[@]}"; do
        stow -d "$DOTFILES_PATH" -t "$TARGET_PATH" "$dotfile"
    done
fi
