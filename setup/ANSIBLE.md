# Setup com Ansible

Playbook Ansible equivalente ao script `setup.sh`.

## Tarefas implementadas

| Tarefa | Descrição |
|--------|-----------|
| **Update System** | Atualiza o sistema (apt, paru, dnf) |
| **Clean Scripts** | Remove arquivos antigos (opcional com `-e force_clean=true`) |
| **Configure Repositories** | Configura repositórios por distro (`apt_repository`/`yum_repository`) |
| **Install Packages** | Instala pacotes específicos por distribuição |
| **Execute Scripts** | Executa scripts personalizados |
| **Configure Dotfiles** | Link dos dotfiles com GNU Stow |

## Pré-requisitos

```bash
# Instalar Ansible
sudo apt install ansible  # Debian/Ubuntu
paru -S ansible          # Arch
sudo dnf install ansible # Fedora

# Instalar stow
sudo apt install stow    # Debian/Ubuntu
paru -S stow            # Arch
sudo dnf install stow   # Fedora
```

## Uso

### Instalação básica
```bash
cd setup
ansible-playbook setup.yml
```

### Com limpeza forçada (clean)
```bash
ansible-playbook setup.yml -e force_clean=true
```

### Com caminhos customizados
```bash
ansible-playbook setup.yml \
  -e dotfiles_path="/custom/path" \
  -e target_path="/home/user"
```

### Modo verbose (debug)
```bash
ansible-playbook setup.yml -vv
```

### Verificar o que será feito (dry-run)
```bash
ansible-playbook setup.yml --check
```

## Variáveis disponíveis

| Variável | Padrão | Descrição |
|----------|--------|-----------|
| `force_clean` | false | Executa scripts de limpeza |
| `dotfiles_path` | `.` | Path dos dotfiles |
| `target_path` | `$HOME` | Destino dos links de stow |
| Configuração de pacotes/repos | `setup/packages.yml` | Variáveis Ansible com pacotes, repositórios e scripts por distro |

## Exemplo com todas as variáveis

```bash
ansible-playbook setup.yml \
  -e force_clean=true \
  -e dotfiles_path="." \
  -e target_path="$HOME" \
  -v
```

## Comparação com script bash

### Script bash
```bash
./setup.sh -f -d . -t ~
```

### Ansible equivalente
```bash
ansible-playbook setup.yml -e force_clean=true
```

## Notas

- O playbook roda localmente (`hosts: localhost`)
- Executado sem `become` por padrão (exceto onde necessário)
- Erros em scripts individuais não interrompem o playbook
- Suporta Debian/Ubuntu, Arch e Fedora
- Carrega configuração do arquivo `setup/packages.yml` automaticamente
