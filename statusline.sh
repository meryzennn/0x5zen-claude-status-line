#!/usr/bin/env bash
# Claude Code status line for macOS/Linux (bash + jq). Same layout as statusline.ps1.
input=$(cat)
command -v jq >/dev/null 2>&1 || { echo 'status unavailable (install jq)'; exit 0; }

S=$'\x1f' # non-whitespace separator so empty fields survive `read`
IFS=$S read -r model ctx effort cwd five_pct five_reset week_pct week_reset < <(
  jq -r --arg s "$S" '
    def pct: if . == null then "" else floor end;
    [ (.model.display_name // "model"),
      (.context_window.used_percentage | pct),
      (.effort.level // ""),
      (.workspace.current_dir // .cwd // ""),
      (.rate_limits.five_hour.used_percentage | pct),
      (.rate_limits.five_hour.resets_at // ""),
      (.rate_limits.seven_day.used_percentage | pct),
      (.rate_limits.seven_day.resets_at // "")
    ] | map(tostring) | join($s)' <<<"$input" 2>/dev/null
)
week_reset=${week_reset%$'\r'} # Windows jq ends lines with CRLF
[ -n "$model" ] || model='model'

now=$(date +%s)
reset_in() {
  local s=$(( ${1:-$now} - now )); (( s < 0 )) && s=0
  local d=$((s / 86400)) h=$((s % 86400 / 3600)) m=$((s % 3600 / 60))
  if (( d > 0 )); then echo "${d}d ${h}h"; elif (( h > 0 )); then echo "${h}h ${m}m"; else echo "${m}m"; fi
}
# rate_limits only exists for Pro/Max after the first API response
rate() { if [ -z "$1" ]; then echo '--'; else echo "$1% (reset $(reset_in "$2"))"; fi; }

folder='--'; branch=''
if [ -n "$cwd" ]; then
  folder=${cwd%/}; folder=${folder##*/}
  branch=$(git -C "$cwd" branch --show-current 2>/dev/null | head -n 1)
fi
[ -n "$branch" ] || branch='--'

e=$'\e'
# effort is absent when the model doesn't support it
effort_text=''
case "$effort" in
  '') ;;
  max)
    rb=('255;85;85' '255;200;60' '90;170;255'); t=''
    for i in 0 1 2; do t+="${e}[38;2;${rb[i]}m${effort:i:1}"; done
    effort_text=" · ${t}${e}[0m" ;;
  *)
    case "$effort" in low) c=32 ;; medium) c=94 ;; high) c=91 ;; xhigh) c=35 ;; *) c=0 ;; esac
    effort_text=" · ${e}[${c}m${effort}${e}[0m" ;;
esac

ctx_text=${ctx:+$ctx%}
printf '%s\n' "${e}[38;2;217;119;87m✻${e}[0m ${model}${effort_text} | ${e}[32mctx: ${ctx_text:---}${e}[0m | 📁 ${folder} | ${e}[34m ${branch}${e}[0m | ${e}[33m⏳ 5h: $(rate "$five_pct" "$five_reset")${e}[0m | ${e}[36m📅 7d: $(rate "$week_pct" "$week_reset")${e}[0m"
