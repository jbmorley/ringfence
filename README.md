# Ringfence

Lightweight scripts for working with `multipass` for development

> [!IMPORTANT]
>
> You probably don't want to use Ringfence yourself; it's designed for my specific use case and, as it grows, I can't shake the feeling that there's some  'not invented here' going on, especially as it gains ever more Docker Compose like features.

## Overview

Ringfence is very much work-in-progress---it's a collection of scripts to help me use Canonical's [Multipass](https://canonical.com/multipass) to give me some level of isolation during local development. It is intentionally small, with minimal dependencies to discourage installing any unnecessary host-side tools.

## Install

You should not use Ringfence without reading the (small amount of) code and convincing yourself you're happy with what it's doing; it's meant to be one of the few things you trust to install on your host. Making Ringfence available through a package manager like Homebrew (at least on macOS) is at-odds with the goals of avoiding unnecessary host-side non-isolated tooling.

- Install [Multipass](https://canonical.com/multipass)

- Clone the repository and install:

  ```sh
  git clone https://github.com/jbmorley/ringfence.git
  echo "PATH=\$PATH:`pwd`" >> ~/.zshrc
  ```

## Usage

```sh
ringfence shell
```

Commands:

- `shell` -- start a new Multipass VM (creating it if necessary), with the current working directory mounted
- `reset` -- stop, delete, and purge all Multipass VMs created by Ringfence

## Philosophy

(Expect this to evolve.)

- Development tools are susceptible to supply chain attacks and represent an increasingly large attack surface; their reach should be limited and they should not be able to access secrets wherever possible.
- Git commits should only occur host-side; these are a trusted operation, need access to signing keys, and represent one of the best protections we have.
- Git pushes should only ever host-side; guests should not have access to the remote repository.

Practically, this seems to result in my having two shells open whenever I'm working: one `ringfence` shell, and one host shell.

## Tools

Right now, the tools installed by Ringfence are hard-coded to match my preferences. If I find a need, or there's a demand, I'll add some simple per-install configuration for this.

## Configuration

Ringfence currently provides a few different mechanisms to tailor the VM and guest-side tooling:

- `ringfence.json`:

  ```json
    {
        "disk": "5GB",
        "memory": "32GB",
        "mounts": [
            "~/Projects/download-github-releases"
        ],
        "packages": [
            "cowsay"
        ]
    }
  ```

  - `disk` –- disk size; defaults to `5GB`
  - `memory` -- memory size; defaults to `1GB`
  - `mounts` -- list of additional paths to mount into the guest

- `ringfence-setup.sh` -- executed in the guest on first-run

  This will probably be rolled into `ringfence.json` in the future.

Configuration for guest-side tooling is copied in from the host every time a new Multipass VM is started using by running the `ringfence` command, ensuring they match the host at the beginning of the session. They are not mounted into the guest to prevent the guest from modifying them and affecting host behaviour or that of other sessions.

## Wish List

- One-shot VMs that get deleted and purged immediately on shutdown
- Reference-counted sessions (right now VMs shut down automatically on termination of the first shell)
- Simple git wrapper that flags `commit` and remote operation commands
- Isolate host-side commit from commit hooks
