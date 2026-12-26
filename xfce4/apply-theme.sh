#!/usr/bin/env bash
# Apply Catppuccin Mocha + JetBrainsMono Nerd Font live to xfce4-terminal via xfconf-query
set -euo pipefail

command -v xfconf-query >/dev/null 2>&1 || exit 0

set_prop() {
    xfconf-query -c xfce4-terminal -p "$1" -n -t "$2" -s "$3"
}

set_prop /background-mode             string "TERMINAL_BACKGROUND_TRANSPARENT"
set_prop /background-darkness         double 0.90
set_prop /color-foreground            string "#cdd6f4"
set_prop /color-background            string "#1e1e2e"
set_prop /color-cursor                string "#f5e0dc"
set_prop /color-cursor-foreground     string "#1e1e2e"
set_prop /color-cursor-use-default    bool   false
set_prop /color-selection             string "#1e1e2e"
set_prop /color-selection-background  string "#f5e0dc"
set_prop /color-selection-use-default bool   false
set_prop /color-palette               string "#45475a;#f38ba8;#a6e3a1;#f9e2af;#89b4fa;#f5c2e7;#94e2d5;#bac2de;#585b70;#f38ba8;#a6e3a1;#f9e2af;#89b4fa;#f5c2e7;#94e2d5;#a6adc8"
set_prop /color-use-theme             bool   false
set_prop /font-name                   string "JetBrainsMono Nerd Font 11"
set_prop /font-use-system             bool   false
set_prop /misc-menubar-default        bool   false
set_prop /misc-borders-default        bool   false
set_prop /scrolling-bar               string "TERMINAL_SCROLLBAR_NONE"
set_prop /scrolling-lines             uint   10000
set_prop /misc-cursor-shape           string "TERMINAL_CURSOR_SHAPE_IBEAM"
set_prop /misc-bell                   bool   false
