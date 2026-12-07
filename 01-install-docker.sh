#!/usr/bin/env bash
# =============================================================================
# 01-install-docker.sh
# Install Docker Engine on Ubuntu from Docker's official apt repository.
# Usage: sudo ./01-install-docker.sh
# =============================================================================
set -Eeuo pipefail
trap 'echo "ERROR (exit $?) at line $LINENO: $BASH_COMMAND" >&2' ERR

[[ $EUID -eq 0 ]] || { echo "Run as root: sudo $0"; exit 1; }

# shellcheck disable=SC1091
. /etc/os-release
[[ "${ID:-}" == "ubuntu" ]] || { echo "This script is for Ubuntu (found: ${ID:-unknown})."; exit 1; }

echo "==> Removing conflicting packages (if any)"
CONFLICTS=(docker.io docker-doc docker-compose docker-compose-v2 podman-docker containerd runc)
INSTALLED=()
for p in "${CONFLICTS[@]}"; do
  dpkg -s "$p" >/dev/null 2>&1 && INSTALLED+=("$p")
done
if (( ${#INSTALLED[@]} > 0 )); then
  echo "    Removing: ${INSTALLED[*]}"
  apt-get remove -y "${INSTALLED[@]}"
fi

echo "==> Adding Docker's apt repository"
apt-get update -qq
apt-get install -y -qq ca-certificates curl
install -m 0755 -d /etc/apt/keyrings
curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc
chmod a+r /etc/apt/keyrings/docker.asc
echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.asc] https://download.docker.com/linux/ubuntu ${UBUNTU_CODENAME:-$VERSION_CODENAME} stable" \
  > /etc/apt/sources.list.d/docker.list

echo "==> Installing Docker Engine, CLI, containerd, Buildx and Compose"
apt-get update -qq
apt-get install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin

systemctl enable --now docker

# Let the user who ran sudo use docker without sudo
if [[ -n "${SUDO_USER:-}" && "$SUDO_USER" != "root" ]]; then
  usermod -aG docker "$SUDO_USER"
  echo "==> Added $SUDO_USER to the docker group. Log out and back in (or run: newgrp docker)."
fi

echo
docker --version
docker compose version
echo
echo "Done. Test with: docker run --rm hello-world"
