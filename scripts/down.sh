set -euo pipefail

ENV="${1:-dev}"

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

case "$ENV" in
  dev)
    make down-dev
    ;;
  prod)
    make down-prod
    ;;
  *)
    echo "Unknown env: $ENV (use: dev|prod)"
    exit 1
    ;;
esac

