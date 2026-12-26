#!/usr/bin/env bash
input=$(cat)

model=$(echo "$input" | jq -r '.model.display_name // "Unknown Model"')
cwd=$(echo "$input" | jq -r '.workspace.current_dir // .cwd // empty')
style=$(echo "$input" | jq -r '.output_style.name // empty')
used_pct=$(echo "$input" | jq -r '.context_window.used_percentage // empty')
used_tok=$(echo "$input" | jq -r '.context_window.used // empty')
total_tok=$(echo "$input" | jq -r '.context_window.total // empty')

# Share context % with the i3 bar block (hooks/cc-sessions).
sid=$(echo "$input" | jq -r '.session_id // empty')
if [ -n "$sid" ] && [ -n "$used_pct" ]; then
  mkdir -p "${XDG_RUNTIME_DIR:-/tmp}/cc-state"
  printf '%s' "${used_pct%.*}" > "${XDG_RUNTIME_DIR:-/tmp}/cc-state/$sid.ctx"
fi

dim=$'\e[2m'; bold=$'\e[1m'; reset=$'\e[0m'; yellow=$'\e[33m'

if [ -n "$used_pct" ]; then
  pct_int=${used_pct%.*}; [ -z "$pct_int" ] && pct_int=0
  filled=$(( pct_int / 10 )); [ "$filled" -gt 10 ] && filled=10; [ "$filled" -lt 0 ] && filled=0
  empty=$(( 10 - filled ))
  bar=""
  for ((i=0; i<filled; i++)); do bar="${bar}█"; done
  for ((i=0; i<empty; i++)); do bar="${bar}░"; done
  remaining=""
  if [ -n "$used_tok" ] && [ -n "$total_tok" ]; then
    left_k=$(( (total_tok - used_tok) / 1000 ))
    remaining=" ${dim}${left_k}k left${reset}"
  fi
  ctx=$(printf "[%s] %d%%%s" "$bar" "$pct_int" "$remaining")
else
  ctx="[░░░░░░░░░░] -"
fi

git_part=""
if [ -n "$cwd" ] && { [ -d "$cwd/.git" ] || [ -f "$cwd/.git" ]; }; then
  branch=$(git -C "$cwd" symbolic-ref --short HEAD 2>/dev/null || git -C "$cwd" rev-parse --short HEAD 2>/dev/null)
  if [ -n "$branch" ]; then
    short="${branch#*/}"
    max=20
    if [ "${#short}" -gt "$max" ]; then
      short="${short:0:$max}…"
    fi
    dirty=""
    [ -n "$(git -C "$cwd" status --porcelain 2>/dev/null | head -n1)" ] && dirty="${yellow}*${reset}"
    git_part=" ${dim}⎇${reset} ${short}${dirty}"
  fi
fi

style_part=""
[ -n "$style" ] && [ "$style" != "default" ] && [ "$style" != "null" ] && style_part=" ${dim}[${style}]${reset}"

printf "%s  %s%s  %s" "${git_part# }" "${bold}${model}${reset}" "$style_part" "$ctx"
