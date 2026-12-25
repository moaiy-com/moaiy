#!/usr/bin/env bash
# Copy Moaiy license, trademark, and third-party notice files into a
# distribution directory (app Resources or DMG staging folder).
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

usage() {
  cat <<'EOF'
Usage:
  ./scripts/copy_distribution_licenses.sh <destination-directory>
EOF
}

if [[ "${1:-}" == "-h" || "${1:-}" == "--help" ]]; then
  usage
  exit 0
fi

if [[ $# -ne 1 ]]; then
  usage
  exit 1
fi

DEST_DIR="$1"
mkdir -p "$DEST_DIR" "$DEST_DIR/LICENSES"

required_files=(
  "$ROOT_DIR/LICENSE"
  "$ROOT_DIR/THIRD_PARTY_NOTICES.md"
  "$ROOT_DIR/TRADEMARKS.md"
  "$ROOT_DIR/LICENSES/GPL-3.0.txt"
  "$ROOT_DIR/LICENSES/GPL-2.0.txt"
  "$ROOT_DIR/LICENSES/LGPL-2.1.txt"
  "$ROOT_DIR/LICENSES/LGPL-3.0.txt"
  "$ROOT_DIR/LICENSES/OFL-1.1.txt"
)

for required in "${required_files[@]}"; do
  if [[ ! -f "$required" ]]; then
    echo "ERROR: required license file missing: $required" >&2
    exit 1
  fi
done

cp "$ROOT_DIR/LICENSE" "$DEST_DIR/LICENSE"
cp "$ROOT_DIR/THIRD_PARTY_NOTICES.md" "$DEST_DIR/THIRD_PARTY_NOTICES.md"
cp "$ROOT_DIR/TRADEMARKS.md" "$DEST_DIR/TRADEMARKS.md"
cp "$ROOT_DIR/LICENSES/"*.txt "$DEST_DIR/LICENSES/"

echo "Copied distribution licenses to $DEST_DIR"
