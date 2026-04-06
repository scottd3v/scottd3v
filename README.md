# scottd3v

Mac Mini M4 setup — from fresh box to fully loaded dev machine.

## Quick Start

```bash
git clone https://github.com/scottd3v/scottd3v.git
cd scottd3v/scripts
chmod +x *.sh
```

Run each script in order:

| # | Script | What It Does |
|---|--------|-------------|
| 01 | `./01-system-settings.sh` | Dock, Finder, energy, screen sharing |
| 02 | `./02-homebrew-node-python.sh` | Homebrew, nvm + Node LTS, pyenv + Python 3.12 |
| 03 | `./03-dev-tools.sh` | VS Code, Docker, Obsidian, Slack, Discord, Claude Code, Git, SSH |
| 04 | `./04-github-repos.sh` | Clone all private repos to ~/Developer |
| 05 | `./05-home-assistant.sh` | Home Assistant in Docker (data on external drive) |
| 06 | `./06-tailscale-ssh.sh` | Tailscale VPN + SSH config for Ubuntu/N8N server |
| 07 | `./07-storage-tricks.sh` | Move Xcode/Docker/npm/brew caches to external drive |

## Details

- **External drive:** `/Volumes/SreedMacMini-External`
- **Projects:** `~/Developer` (private GitHub repos)
- **Home Assistant:** `http://localhost:8123`
- **N8N server:** `ssh n8n-server` (via Tailscale)

Every script is safe to re-run and tells you what it's doing as it goes.
