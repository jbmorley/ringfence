#!/bin/bash

set -eo pipefail

RINGFENCE_STATE_DIRECTORY="$HOME/.state/ringfence"

RINGFENCE_MARKER_PATH="$RINGFENCE_STATE_DIRECTORY/done"
RINGFENCE_SETUP_MARKER_PATH="$RINGFENCE_STATE_DIRECTORY/setup-complete"

WORK="$1"

mkdir -p "$RINGFENCE_STATE_DIRECTORY"

if [ ! -f "$RINGFENCE_MARKER_PATH" ]; then

    # TODO: Conditional with support for global settings.
    sudo tee /etc/netplan/60-mtu.yaml >/dev/null <<'EOF'
network:
    version: 2
    ethernets:
        eth0:
            mtu: 1300
EOF
    sudo chmod 600 /etc/netplan/60-mtu.yaml
    sudo netplan apply

    # Update and install build dependencies.
    sudo apt-get -y update
    sudo apt-get -y install build-essential git-lfs rename hx

    # Ensure we load ~/.ringfence_env in both interactive and non-interactive environments.
    line='[ -f ~/.ringfence_env ] && . ~/.ringfence_env'
    grep -qxF "$line" ~/.bashrc || sed -i "1i $line" ~/.bashrc

    # Enable Git LFS.
    git lfs install

    # Install mise.
    curl -fsSL https://mise.run | sh
    echo "eval \"\$(/home/ubuntu/.local/bin/mise activate bash)\"" >> ~/.ringfence_env

    # Out-of-tree uv
    echo "export UV_PROJECT_ENVIRONMENT=\"\$HOME/.venv\"" >> ~/.ringfence_env

    if [ -f "ringfence.json" ]; then

        # Optionally install coding agents.
        agents=$(jq -r '(.agents // [])[]' ringfence.json) || { echo "Failed to read agents from ringfence.json" >&2; exit 1; }
        while IFS= read -r agent; do
            [ -n "$agent" ] || continue
            case "$agent" in
                claude)
                    echo "Installing Claude Code..."
                    curl -fsSL https://claude.ai/install.sh | bash
                    ;;
                *)
                    echo "Unknown agent '$agent'." >&2
                    exit 1
                    ;;
            esac
        done <<< "$agents"

        # Configure the path.
        paths=$(jq -r '(.path // [])[]' ringfence.json) || { echo "Failed to read path from ringfence.json" >&2; exit 1; }
        while IFS= read -r path; do
            [ -n "$path" ] || continue
            path="${path/#\~//home/ubuntu}"
            echo "export PATH=\"\$PATH:$path\"" >> ~/.ringfence_env
        done <<< "$paths"

    fi

    # claude-skills
    # pushd ~/Projects/claude-skills
    # ./install.sh
    # popd

    echo "cd \"$WORK\"" >> ~/.bashrc
    echo "PS1='⭕️ \\W\\$ '" >> ~/.bashrc

    # Mark that we're configured.
    touch "$RINGFENCE_MARKER_PATH"

fi

# Update.
sudo apt-get -y update
sudo apt-get -y upgrade
sudo apt-get -y auto-remove

# Run custom setup script.
cd "$WORK"
if [[ ! -f "$RINGFENCE_SETUP_MARKER_PATH" ]] && [[ -f "ringfence-setup.sh" ]]; then
    echo "Running custom setup script..."
    source "ringfence-setup.sh"
    touch "$RINGFENCE_SETUP_MARKER_PATH"
fi

# Install extra packages.
if [ -f "ringfence.json" ]; then
    while IFS= read -r package; do
        sudo apt install -y $package
    done < <(jq -r '.packages[]' "ringfence.json")
fi

# Install mise-based tools.
cd "$WORK"
if [ -f "mise.toml" ]; then
    eval "$(/home/ubuntu/.local/bin/mise activate bash)"
    mise trust
    mise install
fi
