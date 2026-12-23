#!/usr/bin/env bash
set -euo pipefail

# KabutiFlare — One-command VPS Installer & Safe Updater
#   sudo bash deploy.sh              # Fresh install (if .env missing) OR pull + AST + build + health check + rollback
#   sudo bash deploy.sh --fresh      # Run interactive installer (install.sh)
#   sudo bash deploy.sh --no-pull    # Skip git pull, deploy current local code

APP_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$APP_DIR"

MODE="auto"
DO_PULL=1
for arg in "$@"; do
  case "$arg" in
    --fresh|--install) MODE="install" ;;
    --no-pull) DO_PULL=0 ;;
    -h|--help)
      sed -n '3,6p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'
      exit 0
      ;;
    *)
      echo "❌ Unknown option: $arg (use --help)"
      exit 1
      ;;
  esac
done

if [ "$(id -u)" -ne 0 ]; then
  if command -v sudo >/dev/null 2>&1; then
    exec sudo -E bash "${BASH_SOURCE[0]}" "$@"
  fi
  echo "❌ Run as root (sudo bash deploy.sh)"
  exit 1
fi

if [ "$MODE" = "install" ] || [ ! -f "$APP_DIR/.env" ]; then
  echo "==> No .env found (or --fresh passed) — running install.sh..."
  exec bash "$APP_DIR/install.sh"
fi

if ! command -v docker >/dev/null 2>&1; then
  echo "==> Installing Docker..."
  curl -fsSL https://get.docker.com | sh
fi
if ! docker info >/dev/null 2>&1; then
  systemctl enable --now docker 2>/dev/null || service docker start
  sleep 2
fi
if ! docker compose version >/dev/null 2>&1; then
  apt-get update -y && apt-get install -y docker-compose-plugin
fi

if [ "$DO_PULL" -eq 1 ] && [ -d "$APP_DIR/.git" ] && git remote get-url origin >/dev/null 2>&1; then
  echo "==> Pulling latest changes from GitHub (git pull --ff-only)..."
  git pull --ff-only || {
    echo "⚠️ git pull failed. Run 'sudo bash deploy.sh --no-pull' to deploy current local code."
    exit 1
  }
fi

echo "==> [1/4] Python AST syntax check..."
python3 -B -c "import ast, pathlib; [ast.parse(p.read_text(encoding='utf-8'), filename=str(p)) for p in pathlib.Path('.').glob('*.py')]"

PREV_IMG="$(docker inspect -f '{{.Image}}' kabutiflare 2>/dev/null || true)"
PREV_ST="$(docker inspect -f '{{.State.Status}}' kabutiflare 2>/dev/null || echo 'missing')"
IMG_NAME="$(docker compose config --images 2>/dev/null | head -n1 || echo kabutiflare-kabutiflare)"
if [ -n "$PREV_IMG" ] && [ "$PREV_ST" = "running" ]; then
  docker tag "$PREV_IMG" kabutiflare:rollback 2>/dev/null || true
  echo "🧷 Saved rollback tag: kabutiflare:rollback"
fi

mkdir -p "$APP_DIR/data"

echo "==> [2/4] Building new Docker image (live bot unaffected)..."
docker compose build

echo "==> [3/4] Starting updated kabutiflare container..."
docker compose up -d --no-build

echo "==> [4/4] Verifying container startup..."
sleep 10
ST="$(docker inspect -f '{{.State.Status}}' kabutiflare 2>/dev/null || echo 'missing')"
RST="$(docker inspect -f '{{.RestartCount}}' kabutiflare 2>/dev/null || echo '99')"
if [ "$ST" = "running" ] && [ "$RST" = "0" ]; then
  echo "✅ kabutiflare is RUNNING cleanly!"
  docker compose ps
  exit 0
fi

echo "❌ kabutiflare failed (status=${ST}, restarts=${RST}) — rolling back..."
docker compose logs --tail=25 || true
if [ -n "$PREV_IMG" ] && docker image inspect kabutiflare:rollback >/dev/null 2>&1; then
  docker tag kabutiflare:rollback "$IMG_NAME"
  docker compose up -d --no-build
  echo "↩️ Rolled back to kabutiflare:rollback"
fi
exit 1
