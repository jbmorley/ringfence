#!/bin/bash

set -e

RINGFENCE_STATE_DIRECTORY="$HOME/.state/ringfence"

RINGFENCE_MARKER_PATH="$RINGFENCE_STATE_DIRECTORY/done"
RINGFENCE_SETUP_MARKER_PATH="$RINGFENCE_STATE_DIRECTORY/setup-complete"

WORK="$HOME/work"

mkdir -p "$RINGFENCE_STATE_DIRECTORY"

# Update packages.
# We do this before everything else to ensure we're able to install our required tools.
sudo apt-get -y update
sudo apt-get -y upgrade
sudo apt-get -y auto-remove

if [ ! -f "$RINGFENCE_MARKER_PATH" ]; then

    # Install build dependencies.
    sudo apt-get -y install build-essential git-lfs rename hx

    # Enable Git LFS.
    git lfs install

    # Install mise.
    curl -fsSL https://mise.run | sh
    echo "eval \"\$(/home/ubuntu/.local/bin/mise activate bash)\"" >> ~/.bashrc

    # claude-skills
    # pushd ~/Projects/claude-skills
    # ./install.sh
    # popd

    # Claude.
    # curl -fsSL https://claude.ai/install.sh | bash

    # Run claude.
    # cd ~/"Projects/$PROJECT"
    # ~/.local/bin/claude

    # Ensure we open in the correct directory.
    echo "cd /home/ubuntu/work" >> ~/.bashrc

    # Mark that we're configured.
    touch "$RINGFENCE_MARKER_PATH"

fi

# Run custom setup script.
cd "$WORK"
if [[ ! -f "$RINGFENCE_SETUP_MARKER_PATH" ]] && [[ -f "ringfence-setup.sh" ]]; then
    echo "Running custom setup script..."
    source "ringfence-setup.sh"
    touch "$RINGFENCE_SETUP_MARKER_PATH"
fi

# Install extra packages.
cd "$WORK"
if [ -f "packages.txt" ]; then
    xargs -a <(awk '! /^ *(#|$)/' packages.txt) -r -- sudo apt-get install -y
fi

# Install mise-based tools.
cd "$WORK"
if [ -f "mise.toml" ]; then
    eval "$(/home/ubuntu/.local/bin/mise activate bash)"
    mise trust
    mise install
fi

# Out-of-tree uv
export UV_PROJECT_ENVIRONMENT="$HOME/.venv"
