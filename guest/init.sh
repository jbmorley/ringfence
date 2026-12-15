#!/bin/bash

RINGFENCE_STATE_DIRECTORY=~/.state/ringfence

RINGFENCE_MARKER_PATH="$RINGFENCE_STATE_DIRECTORY/done"

mkdir -p "$RINGFENCE_STATE_DIRECTORY"

# Update packages.
# We do this before everything else to ensure we're able to install our required tools.
sudo apt-get -y update
sudo apt-get -y upgrade
sudo apt-get -y auto-remove

if [ ! -f "$RINGFENCE_MARKER_PATH" ]; then

    # Install build dependencies.
    sudo apt-get -y install build-essential git-lfs hx

    # Enable Git LFS.
    git lfs install

    # Configure Git.
    git config --global user.name "Jason Morley"
    git config --global user.email "hello@jbmorley.co.uk"

    # Install mise.
    curl -fsSL https://mise.run | sh
    echo "eval \"\$(/home/ubuntu/.local/bin/mise activate bash)\"" >> ~/.bashrc
    eval "$(/home/ubuntu/.local/bin/mise activate bash)"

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
    echo "cd ~/work" >> ~/.bashrc

    # Mark that we're configured.
    touch "$RINGFENCE_MARKER_PATH"

fi

# Install mise-based tools.
cd "~/work"
if [ -f "mise.toml" ]; then
    mise trust
    mise install
fi
