# Docker Setup

Install Docker Engine on Ubuntu from Docker's official apt repository, with Buildx and the Compose plugin.

| Script | Runs on | What it does |
| --- | --- | --- |
| `01-install-docker.sh` | The Ubuntu server | Removes conflicting packages, adds Docker's apt repo, installs Docker Engine, CLI, containerd, Buildx and Compose, and adds your user to the `docker` group |

## Before you start

- Ubuntu 22.04 or 24.04 (amd64 or arm64) with internet access.
- A user with `sudo`.

## Install

```bash
git clone <this-repo-url>
cd Docker-Setup
chmod +x *.sh
sudo ./01-install-docker.sh
```

Then log out and back in, or run `newgrp docker`, so you can use `docker` without `sudo`.

## Verify

```bash
docker run --rm hello-world
docker compose version
systemctl status docker
```

## Quick method (test machines only)

Docker's convenience script installs the same packages in one line. Don't use it on production servers: it always installs the latest version, with no prompt.

```bash
curl -fsSL https://get.docker.com | sudo sh
sudo usermod -aG docker $USER
newgrp docker
```

## Troubleshooting

| Symptom | Cause | Fix |
| --- | --- | --- |
| `permission denied while trying to connect to the Docker daemon socket` | Your user isn't in the `docker` group yet, or you haven't logged in again | `sudo usermod -aG docker $USER`, then log out and back in |
| `Conflicting values set for option Signed-By` | An older Docker repo entry exists | Remove old `docker*.list` files in `/etc/apt/sources.list.d/` and re-run |
| `docker: command not found` after install | The install failed partway | Re-run the script and read the first `ERROR` line |

## Notes

- Being in the `docker` group is the same as having root on the host. Only add users you trust.
- Upstream docs: https://docs.docker.com/engine/install/ubuntu/
