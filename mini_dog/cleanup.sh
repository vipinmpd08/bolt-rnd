#!/bin/sh
# Stop Bolt, remove his container and image, and free the disk space they used.
# Only touches this project: the other websites' containers and images on the Pi are left alone.
#
#   ./cleanup.sh            stop Bolt and remove his container, image and build cache
#   ./cleanup.sh --data     also delete his memories (data/)
set -e
cd "$(dirname "$0")"

echo "Disk before:"; df -h / | tail -1

# Stop and remove the container (so "restart: unless-stopped" can't bring it back),
# plus the bolt-mini-dog image and any leftover one-off "run --rm" containers
docker compose down --rmi all --volumes --remove-orphans

# Old untagged copies of the image left behind by earlier rebuilds, and build cache
docker image prune -f
docker builder prune -f

if [ "$1" = "--data" ]; then
  rm -rf data
  echo "Deleted data/ (Bolt's memories)"
fi

echo "Disk after:"; df -h / | tail -1
echo "Bolt is stopped. Start him again with: docker compose up -d --build"
