# Dotfiles

Configurações pessoais para terminal e editor, com foco em ambiente Linux.

## O que este repositório inclui

- `alacritty/`: configuração do Alacritty.
- `claude/`: configurações relacionadas ao Claude.
- `nvim/`: configuração do Neovim.
- `setup/`: script de bootstrap e lista de pacotes por distribuição.
- `ssh/`: configuração do SSH.
- `tmux/`: configuração do tmux.
- `zsh/`: configuração do zsh.

## Pré-requisitos

- Linux (detectado automaticamente pelo script): Ubuntu/Debian, Arch ou Fedora.
- `jq` instalado (usado pelo script para ler `packages.json`).
- `stow` instalado (para aplicar os dotfiles por symlink).

## Instalação rápida

Na raiz do repositório:

```bash
chmod +x setup/setup.sh
./setup/setup.sh ./setup/packages.json
```

O script faz:

1. Detecta a distribuição Linux.
2. Instala pacotes gerais + específicos da distro.
3. Executa scripts pós-instalação (ex.: instalação do Oh My Zsh).
4. Aplica os dotfiles com GNU Stow.

## Aplicando dotfiles manualmente (opcional)

Se quiser aplicar apenas uma configuração específica, rode o `stow` para cada pasta:

```bash
stow -t ~ nvim
stow -t ~ tmux
stow -t ~ zsh
stow -t ~ alacritty
stow -t ~ claude
stow -t ~ ssh
```

## Pacotes por distribuição

A lista fica em `setup/packages.json`, separada em:

- `general`: pacotes/scripts/dotfiles comuns.
- `ubuntu`, `arch`, `fedora`: complementos específicos.

## Observações

- Em distribuições baseadas em Arch, o script usa `paru` como gerenciador de pacotes.
- O script espera ser executado a partir da raiz do repositório.
- Caso queira customizar o bootstrap, edite `setup/packages.json` e `setup/setup.sh`.

## Licença

Uso pessoal.
