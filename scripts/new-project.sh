#!/usr/bin/env bash
# Scaffold a .devcontainer into a target project from one of the stacks/ profiles.
set -euo pipefail

TEMPLATE_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

STACK="node-monorepo-postgres-redis-mailhog"
NAME=""
SLUG=""
FRONTEND_DIR="frontend"
BACKEND_DIR="backend"
DB_NAME=""

usage() {
  cat <<EOF
Usage: $0 <target-project-dir> [options]

Options:
  --stack NAME         Stack profile from stacks/ (default: ${STACK})
  --name NAME          Display name for devcontainer.json (default: target dir basename)
  --slug SLUG          Workspace folder slug used in paths (default: target dir basename)
  --frontend-dir DIR   Frontend app subfolder (default: ${FRONTEND_DIR})
  --backend-dir DIR    Backend app subfolder (default: ${BACKEND_DIR})
  --db-name NAME       Postgres database name (default: same as slug)

Example:
  $0 ../my-new-app --name "My New App" --frontend-dir web --backend-dir api
EOF
  exit 1
}

[ $# -ge 1 ] || usage
TARGET="$1"; shift

while [ $# -gt 0 ]; do
  case "$1" in
    --stack) STACK="$2"; shift 2 ;;
    --name) NAME="$2"; shift 2 ;;
    --slug) SLUG="$2"; shift 2 ;;
    --frontend-dir) FRONTEND_DIR="$2"; shift 2 ;;
    --backend-dir) BACKEND_DIR="$2"; shift 2 ;;
    --db-name) DB_NAME="$2"; shift 2 ;;
    -h|--help) usage ;;
    *) echo "Unknown option: $1" >&2; usage ;;
  esac
done

mkdir -p "$TARGET"
TARGET="$(cd "$TARGET" && pwd)"
BASENAME="$(basename "$TARGET")"
NAME="${NAME:-$BASENAME}"
SLUG="${SLUG:-$BASENAME}"
DB_NAME="${DB_NAME:-$SLUG}"

SRC="$TEMPLATE_ROOT/stacks/$STACK"
if [ ! -d "$SRC" ]; then
  echo "Unknown stack '$STACK' (looked in $SRC)" >&2
  echo "Available stacks:" >&2
  ls "$TEMPLATE_ROOT/stacks" >&2
  exit 1
fi

DEST="$TARGET/.devcontainer"
if [ -e "$DEST" ]; then
  echo "Refusing to overwrite existing $DEST" >&2
  exit 1
fi

cp -r "$SRC" "$DEST"

find "$DEST" -type f -print0 | xargs -0 sed -i \
  -e "s/__PROJECT_NAME__/${NAME}/g" \
  -e "s/__PROJECT_SLUG__/${SLUG}/g" \
  -e "s/__FRONTEND_DIR__/${FRONTEND_DIR}/g" \
  -e "s/__BACKEND_DIR__/${BACKEND_DIR}/g" \
  -e "s/__DB_NAME__/${DB_NAME}/g"

echo "Scaffolded .devcontainer (stack: ${STACK}) into ${DEST}"
echo
echo "Next steps:"
echo "  1. Review ${DEST}/devcontainer.json and docker-compose.yml"
echo "  2. Make sure '${FRONTEND_DIR}/' and '${BACKEND_DIR}/' exist in ${TARGET}"
echo "  3. If the project needs a private registry token (e.g. GITHUB_PAT), set it"
echo "     as a persistent user env var on this machine (see README)"
echo "  4. Open ${TARGET} in VS Code and run 'Dev Containers: Reopen in Container'"
