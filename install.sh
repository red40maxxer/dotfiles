#!/usr/bin/env bash
# Personal dotfiles installer — idempotent symlinks with automatic .bak backups
set -euo pipefail

DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

link_path() {
    local src="$1"
    local dst="$2"
    mkdir -p "$(dirname "$dst")"

    if [ -L "$dst" ] && [ "$(readlink -f "$dst")" = "$(readlink -f "$src")" ]; then
        printf '  ✓ %s (already linked)\n' "$dst"
        return
    fi

    if [ -L "$dst" ] && [[ "$(readlink "$dst")" == "${HOME}/shoalr/"* ]]; then
        rm "$dst"
    elif [ -e "$dst" ] || [ -L "$dst" ]; then
        local bak="${dst}.bak.$(date +%Y%m%d-%H%M%S)"
        mv "$dst" "$bak"
        printf '  ↺ backed up %s -> %s\n' "$dst" "$bak"
    fi

    ln -s "$src" "$dst"
    printf '  ✓ %s -> %s\n' "$dst" "$src"
}

echo "Linking dotfiles from ${DOTFILES}…"
link_path "${DOTFILES}/i3"                       "${HOME}/.config/i3"
link_path "${DOTFILES}/picom"                    "${HOME}/.config/picom"
link_path "${DOTFILES}/polybar"                  "${HOME}/.config/polybar"
link_path "${DOTFILES}/rofi"                     "${HOME}/.config/rofi"
link_path "${DOTFILES}/dunst"                    "${HOME}/.config/dunst"
link_path "${DOTFILES}/kitty"                    "${HOME}/.config/kitty"
link_path "${DOTFILES}/starship/starship.toml"   "${HOME}/.config/starship.toml"
link_path "${DOTFILES}/skills"                   "${HOME}/.gemini/config/skills"
link_path "${DOTFILES}/skills"                   "${HOME}/.claude/skills"
link_path "${DOTFILES}/claude/settings.json"     "${HOME}/.claude/settings.json"

chmod +x "${DOTFILES}/polybar/launch.sh" "${DOTFILES}/xfce4/apply-theme.sh" "${DOTFILES}/claude/statusline-command.sh" "${DOTFILES}/claude/caveman-statusline.sh" "${DOTFILES}/i3/scripts/"* 2>/dev/null || true

if command -v xfconf-query >/dev/null 2>&1; then
    "${DOTFILES}/xfce4/apply-theme.sh" 2>/dev/null && echo "  ✓ applied Catppuccin Mocha to xfce4-terminal" || true
fi

# Wire Starship into ~/.bashrc if not already present
if [ -f "${HOME}/.bashrc" ] && ! grep -q 'starship init bash' "${HOME}/.bashrc"; then
    cat >> "${HOME}/.bashrc" <<'EOF'

# Starship prompt
if command -v starship >/dev/null 2>&1; then
    eval "$(starship init bash)"
fi
EOF
    echo "  ✓ added starship init to ~/.bashrc"
fi

echo "Done! Reload i3 with \$mod+Shift+r (or run 'i3-msg restart')."
