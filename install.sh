#!/usr/bin/env bash
# install.sh — Symlink myskills into ~/.claude/skills/
#
# Usage:
#   ./install.sh           # install all skills
#   ./install.sh digest    # install a single skill

set -euo pipefail

SKILLS_SRC="$(cd "$(dirname "$0")" && pwd)"
SKILLS_DST="${HOME}/.claude/skills"

mkdir -p "${SKILLS_DST}"

install_skill() {
    local name="$1"
    local src="${SKILLS_SRC}/${name}.md"
    local dst="${SKILLS_DST}/${name}.md"

    if [[ ! -f "${src}" ]]; then
        echo "✗ Skill not found: ${name}.md"
        return 1
    fi

    # Remove existing symlink or file
    rm -f "${dst}"

    # Symlink so edits to the source are reflected immediately
    ln -s "${src}" "${dst}"
    echo "✓ Installed: ${name} → ${dst}"
}

# Determine which skills to install
if [[ $# -gt 0 ]]; then
    for name in "$@"; do
        install_skill "${name}"
    done
else
    # Install all .md skill files (skip README.md)
    for src in "${SKILLS_SRC}"/*.md; do
        local name
        name="$(basename "${src}" .md)"
        if [[ "${name}" == "README" ]]; then
            continue
        fi
        install_skill "${name}"
    done
fi

echo ""
echo "Done. Make sure ~/.claude/skills is in your skills_path:"
echo "  claude config set skills_path ~/.claude/skills"
