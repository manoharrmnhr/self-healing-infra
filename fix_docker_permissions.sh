#!/bin/bash
set -euo pipefail

# fix_docker_permissions.sh
# Idempotent helper to ensure the current user can use Docker without sudo.
# Run with: sudo bash fix_docker_permissions.sh

USER_TO_FIX="${SUDO_USER:-$(whoami)}"

echo "Running Docker permission fix as $(whoami) for target user: $USER_TO_FIX"

# Ensure docker group exists
if ! getent group docker >/dev/null; then
  echo "Creating docker group"
  groupadd docker
else
  echo "docker group already exists"
fi

# Add user to docker group (idempotent)
if id -nG "$USER_TO_FIX" | grep -qw docker; then
  echo "User $USER_TO_FIX is already in the docker group"
else
  echo "Adding $USER_TO_FIX to docker group"
  usermod -aG docker "$USER_TO_FIX"
fi

# Try to restart Docker service if systemd is available
if command -v systemctl >/dev/null 2>&1 && systemctl list-units --type=service | grep -q "docker"; then
  echo "Restarting Docker service via systemctl"
  systemctl restart docker
  echo "Docker service restarted"
else
  echo "systemctl/docker service not found or systemd not active."
  echo "If Docker is managed differently on this host, restart the Docker daemon by your platform's method."
fi

# Provide guidance to the user
cat <<EOF
DONE: Docker permission script finished.
Next steps for your shell session (choose one):
  - Log out and log back in (recommended) OR
  - Run: newgrp docker   (this makes group changes apply in current shell)

After that, verify Docker access as your normal user (no sudo):
  groups
  docker ps -a

If containers from previous runs are stuck and you want this script to forcibly remove them, re-run with --clean option (only if you understand it will stop/remove containers):
  sudo bash fix_docker_permissions.sh --clean

To bring up the monitoring stack again:
  cd /home/manohar/ElevateLabs/self-healing-infra
  docker-compose up -d

EOF

# Optional: --clean flag to remove stubborn containers
if [ "${1:-}" = "--clean" ]; then
  echo "--clean provided: forcibly stopping and removing all containers. Proceeding..."
  docker stop $(docker ps -aq) || true
  docker rm -f $(docker ps -aq) || true
  echo "All containers stopped/removed (best effort)."
fi

exit 0
