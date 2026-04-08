# devtools

A collection of dotfiles, loving curated over my career.

This is my latest AI-assisted variant of my setup script, forged over many failed previous attempts at doing so.

## Quick Start

```bash
# sudo necessary for installing software
sudo ./setup.sh
```

## Configuration

Edit `tools.conf` to define tools and their profiles:

```conf
# Tools Configuration
# Format: tool_name:profile1,profile2,...
bash:minimal
vim:minimal
tmux:development,workstation
nvim:development
vscode:development
fastfetch:workstation
```

Each of these entries will correspond to a `config/$tool` directory, and the `config/$tool/install.sh` can be configured to perform any tool-specific setup actions.

## Usage

### Quick Setup
Installs all tools marked with `minimal` in `tools.conf`.

### Profile Setup
Choose from predefined profiles (e.g., "development", "minimal"). The system will install all tools tagged with that profile.

### Custom Setup
Select individual tools from a checklist. Each tool shows which profiles it belongs to.

## Creating Install Scripts

Each tool should have an `install.sh` script in its config directory:

```bash
#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(CDPATH='' cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
HOME_DIR="${HOME}"

echo "Installing <tool> configuration..."

# Your installation logic here
# Example: Create symlinks, backup existing configs, etc.

echo "<Tool> configuration complete!"
```

## Logs

Installation logs are saved to `install.log` in the project root.

## Adding New Tools

1. Create a directory under `config/` with the tool name
2. Add an `install.sh` script to handle installation/configuration
3. Add the tool to `tools.conf` with appropriate default and profile settings

## License

See repository for license information.
