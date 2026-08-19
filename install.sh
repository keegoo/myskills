#!/usr/bin/env bash
# install.sh — Copy myskills into ~/.claude/skills/
#
# Each skill lives in <repo>/<name>/SKILL.md and is installed to
# ~/.claude/skills/<name>/SKILL.md, the format Claude Code discovers.
#
# Usage:
#   ./install.sh                    # install all skills
#   ./install.sh development-coach  # install a single skill

set -euo pipefail

SKILLS_SRC="$(cd "$(dirname "$0")" && pwd)"
SKILLS_DST="${HOME}/.claude/skills"

mkdir -p "${SKILLS_DST}"

install_skill() {
    local name="$1"
    local src="${SKILLS_SRC}/${name}/SKILL.md"
    local dst_dir="${SKILLS_DST}/${name}"

    if [[ ! -f "${src}" ]]; then
        echo "✗ Skill not found: ${name}/SKILL.md"
        return 1
    fi

    mkdir -p "${dst_dir}"
    cp "${src}" "${dst_dir}/SKILL.md"
    echo "✓ Installed: ${name} → ${dst_dir}/SKILL.md"

    # Remove flat-file copies left by older versions of this script
    if [[ -f "${SKILLS_DST}/${name}.md" ]]; then
        rm "${SKILLS_DST}/${name}.md"
        echo "  removed stale ${name}.md"
    fi
}

# Determine which skills to install
shopt -s nullglob

if [[ $# -gt 0 ]]; then
    for name in "$@"; do
        install_skill "${name}"
    done
else
    # Install all skill directories
    for dir in "${SKILLS_SRC}"/*/; do
        install_skill "$(basename "${dir}")"
    done
fi

echo ""
echo "Done. Make sure ~/.claude/skills is in your skills_path:"
echo "  claude config set skills_path ~/.claude/skills"
echo ""
echo "To update a skill later, re-run: ./install.sh <skill>"
