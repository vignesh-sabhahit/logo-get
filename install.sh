#!/usr/bin/env bash
set -euo pipefail

SKILL_DIR="${HOME}/.claude/skills/logo-get"
RAW_URL="https://raw.githubusercontent.com/vignesh-sabhahit/logo-get/main/SKILL.md"

echo "Installing logo-get skill into ${SKILL_DIR}..."

mkdir -p "${SKILL_DIR}"

if command -v curl >/dev/null 2>&1; then
  curl -fsSL "${RAW_URL}" -o "${SKILL_DIR}/SKILL.md"
elif command -v wget >/dev/null 2>&1; then
  wget -q "${RAW_URL}" -O "${SKILL_DIR}/SKILL.md"
else
  echo "Error: need curl or wget installed." >&2
  exit 1
fi

echo "✓ Installed to ${SKILL_DIR}/SKILL.md"
echo ""
echo "Try it in Claude Code:"
echo "  /logo-get apple, google, microsoft"
echo ""
echo "If you find this useful, please ⭐ star the repo:"
echo "  https://github.com/vignesh-sabhahit/logo-get"
