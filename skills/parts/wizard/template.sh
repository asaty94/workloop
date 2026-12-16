#!/usr/bin/env bash
#
# 人の操作を 1 段ずつ案内するスクリプト。wizard スキルが作る。
#
# 「STAGES」の印より上は、どの wizard でも同じライブラリなので書き換えない。
# 段は、印より下に書く。

set -euo pipefail

# ──────────────────────────────────────────────────────────────────────────
# ライブラリ：どの wizard でも同じ。書き換えない。
# ──────────────────────────────────────────────────────────────────────────

if [[ -t 1 ]] && command -v tput >/dev/null 2>&1 && [[ "$(tput colors 2>/dev/null || echo 0)" -ge 8 ]]; then
  BOLD=$(tput bold || true); DIM=$(tput dim || printf '\033[2m'); RESET=$(tput sgr0 || true)
  BLUE=$(tput setaf 4 || true); GREEN=$(tput setaf 2 || true); YELLOW=$(tput setaf 3 || true)
else
  BOLD=""; DIM=""; RESET=""; BLUE=""; GREEN=""; YELLOW=""
fi

# Author sets this at the top of the stages section.
TOTAL_STAGES=0

_STAGE_INDEX=0
ENV_FILE="${ENV_FILE:-.env}"
WRITTEN_ENV=()    # KEYs written to ENV_FILE this run
WRITTEN_SECRET=() # secret NAMEs set this run
SKIPPED=()        # things we couldn't do (e.g. gh missing)

# _clear wipes the terminal so only the current step is on screen. No-op when
# output isn't a terminal, so piped logs stay readable.
_clear() {
  [[ -t 1 ]] || return 0
  if command -v tput >/dev/null 2>&1 && tput clear 2>/dev/null; then return 0; fi
  printf '\033[2J\033[3J\033[H'
}

# banner "Title" shows the opening frame: what this wizard does.
banner() {
  _clear
  printf '\n%s%s  %s%s\n' "$BOLD" "$BLUE" "$1" "$RESET"
  printf '%s  全 %s 段%s\n\n' "$DIM" "$TOTAL_STAGES" "$RESET"
  printf '%s  操作することを 1 段ずつ案内し、貼り付けた値を決まった場所に書き込みます。\n' "$DIM"
  printf '  Ctrl-C でいつでも止められます。もう一度動かすと最初の段から始まりますが、\n'
  printf '  %s に書き込んだ値は Enter でそのまま使えます。%s\n' "$ENV_FILE" "$RESET"
  pause "Enter で始めます"
}

# stage "Name" clears the screen, then announces a stage and shows progress.
# Clearing keeps only the current step on screen.
stage() {
  _clear
  _STAGE_INDEX=$((_STAGE_INDEX + 1))
  printf '\n%s%s▸ 段 %s/%s · %s%s\n' \
    "$BOLD" "$BLUE" "$_STAGE_INDEX" "$TOTAL_STAGES" "$1" "$RESET"
}

# say "..." prints a plain instruction line.
say()  { printf '  %s\n' "$1"; }
# step "..." is a numbered-feeling action the human takes in the browser.
step() { printf '  %s•%s %s\n' "$BLUE" "$RESET" "$1"; }
note() { printf '  %s%s%s\n' "$DIM" "$1" "$RESET"; }
warn() { printf '  %s⚠ %s%s\n' "$YELLOW" "$1" "$RESET"; }

# open_url URL opens it in the human's browser, cross-platform incl. WSL.
open_url() {
  local url="$1"
  printf '  %s↗ 開きます%s %s\n' "$GREEN" "$RESET" "$url"
  { if   command -v wslview     >/dev/null 2>&1; then wslview "$url"
    elif command -v explorer.exe >/dev/null 2>&1; then explorer.exe "$url"
    elif command -v xdg-open    >/dev/null 2>&1; then xdg-open "$url"
    elif command -v open        >/dev/null 2>&1; then open "$url"
    else false; fi
  } >/dev/null 2>&1 || warn "ブラウザーを開けませんでした。次の URL を開いてください: $url"
}

# pause "msg" waits for the human to confirm they've done the manual part.
pause() {
  printf '  %s%s%s ' "$DIM" "${1:-終わったら Enter を押してください}" "$RESET"
  read -r _ || true
}

# confirm "question" is a y/N gate; returns success on yes.
confirm() {
  local reply=""
  printf '  %s? %s [y/N] ' "$YELLOW" "$1"
  read -r reply || true
  [[ "$reply" =~ ^[Yy] ]]
}

# _existing KEY: current value of KEY in ENV_FILE, if any, with write_env's single
# quotes or a plain dotenv double-quoted value undone.
_existing() {
  [[ -f "$ENV_FILE" ]] || return 1
  local line value q="'" sq="'\\''"; line=$(grep -E "^${1}=" "$ENV_FILE" | tail -n1) || return 1
  value="${line#*=}"
  if [[ "$value" == \'*\' ]]; then value="${value:1:${#value}-2}"; value="${value//"$sq"/$q}"
  elif [[ "$value" == \"*\" ]]; then
    value="${value:1:${#value}-2}"
    [[ "$value" == *[\\\$\"]* ]] && return 1   # escapes, $ or ": can't decode safely; ask again
  fi
  printf '%s' "$value"
}

# ask KEY "Prompt" reads a value into $KEY. Offers the existing .env value as
# a default on re-runs (Enter keeps it). Visible input (non-secret), edited
# with Readline. Fails at EOF with no input.
ask() {
  local key="$1" prompt="$2" current input s=$'\001' e=$'\002' p rc=0
  current=$(_existing "$key" || true)
  # Readline needs the colour codes wrapped in \001..\002 to place the cursor.
  p="  $s$BOLD$e$prompt$s$RESET$e "
  [[ -n "$current" ]] && p+="$s$DIM$e[Enter で今の値を使う]$s$RESET$e "
  read -e -r -p "$p" input || rc=1
  if (( rc )) && [[ -z "$input" ]]; then return 1; fi
  [[ -z "$input" && -n "$current" ]] && input="$current"
  printf -v "$key" '%s' "$input"
}

# ask_secret KEY "Prompt" is like ask, but input is hidden.
ask_secret() {
  local key="$1" prompt="$2" current input rc=0
  current=$(_existing "$key" || true)
  if [[ -n "$current" ]]; then
    printf '  %s%s%s %s[Enter で今の値を使う]%s ' "$BOLD" "$prompt" "$RESET" "$DIM" "$RESET"
  else
    printf '  %s%s%s ' "$BOLD" "$prompt" "$RESET"
  fi
  read -rs input || rc=1
  printf '\n'
  if (( rc )) && [[ -z "$input" ]]; then return 1; fi
  [[ -z "$input" && -n "$current" ]] && input="$current"
  printf -v "$key" '%s' "$input"
}

# ask_file KEY "Prompt" reads a file path and puts the file's contents into $KEY.
# For values that can't be pasted: several lines (PEM, JSON) or 1000+ characters.
# Unescapes the backslashes a terminal adds when a file is dropped on it.
ask_file() {
  local key="$1" prompt="$2" path
  while :; do
    printf '  %s%s%s ' "$BOLD" "$prompt" "$RESET"
    # shellcheck disable=SC2162
    read path || return 1
    path="${path/#\~/$HOME}"
    [[ -f "$path" && -r "$path" && -s "$path" ]] && break
    warn "ファイルを読めないか、中身が空です。もう一度入力してください"
  done
  printf -v "$key" '%s' "$(cat "$path")"
}

# write_env KEY VALUE upserts KEY='VALUE' into ENV_FILE (replaces any existing
# line) and sets $KEY. Idempotent. Creates ENV_FILE at mode 0600; writes through
# a symlink and keeps an existing file's mode.
write_env() {
  local key="$1" value="$2" tmp sq="'\\''"
  if [[ "$value" == *$'\n'* ]]; then
    SKIPPED+=("${ENV_FILE} の ${key}（複数行の値は書き込めません）")
    warn "${key} は複数行なので、${ENV_FILE} に書き込みませんでした"
    return
  fi
  [[ -e "$ENV_FILE" ]] || (umask 077 && : > "$ENV_FILE")
  tmp=$(mktemp)
  grep -vE "^${key}=" "$ENV_FILE" > "$tmp" || true
  printf "%s='%s'\n" "$key" "${value//\'/$sq}" >> "$tmp"
  cat "$tmp" > "$ENV_FILE"
  rm -f "$tmp"
  printf -v "$key" '%s' "$value"
  WRITTEN_ENV+=("$key")
  printf '  %s✓ 書き込みました%s %s → %s\n' "$GREEN" "$RESET" "$key" "$ENV_FILE"
}

# _empty NAME VALUE: true when VALUE is empty, and records it, so that an empty
# value never overwrites what GitHub already has.
_empty() {
  [[ -z "$2" ]] || return 1
  SKIPPED+=("GitHub の ${1}（値が空だったので登録していません）")
  warn "${1} は値が空なので、登録しませんでした"
}

# set_secret NAME VALUE sets a GitHub Actions repo secret via gh. Falls back
# to a warning (and records it) if gh is unavailable or unauthenticated.
set_secret() {
  local name="$1" value="$2"
  if _empty "$name" "$value"; then return; fi
  if command -v gh >/dev/null 2>&1 && gh auth status >/dev/null 2>&1; then
    if printf '%s' "$value" | gh secret set "$name" >/dev/null 2>&1; then
      WRITTEN_SECRET+=("$name")
      printf '  %s✓ 登録しました%s GitHub の secret %s\n' "$GREEN" "$RESET" "$name"
      return
    fi
  fi
  SKIPPED+=("GitHub の secret ${name}（コマンド: gh secret set ${name}）")
  warn "GitHub の secret ${name} を登録できませんでした。後で登録してください"
}

# set_var NAME VALUE sets a GitHub Actions repo variable (non-secret).
set_var() {
  local name="$1" value="$2"
  if _empty "$name" "$value"; then return; fi
  if command -v gh >/dev/null 2>&1 && gh auth status >/dev/null 2>&1; then
    if gh variable set "$name" --body "$value" >/dev/null 2>&1; then
      printf '  %s✓ 登録しました%s GitHub の variable %s\n' "$GREEN" "$RESET" "$name"
      return
    fi
  fi
  SKIPPED+=("GitHub の variable ${name}（コマンド: gh variable set ${name}）")
  warn "GitHub の variable ${name} を登録できませんでした。後で登録してください"
}

# finish clears, then shows a closing summary of everything configured.
finish() {
  _clear
  printf '\n%s%s  ✓ すべての段が終わりました%s\n' "$BOLD" "$GREEN" "$RESET"
  (( ${#WRITTEN_ENV[@]} ))    && note "${ENV_FILE} に書き込んだ値: ${WRITTEN_ENV[*]}"
  (( ${#WRITTEN_SECRET[@]} )) && note "登録した GitHub の secret: ${WRITTEN_SECRET[*]}"
  if (( ${#SKIPPED[@]} )); then
    printf '\n'; warn "まだ終わっていないこと:"
    for s in "${SKIPPED[@]}"; do note "  - $s"; done
  fi
  printf '\n'
}

# ──────────────────────────────────────────────────────────────────────────
# STAGES: ここから下を書く。人の操作 1 つにつき stage を 1 つ置く。
# 下の例を置き換え、TOTAL_STAGES を段の数に合わせる。
# 段はすべて run_wizard の中に書き、最後の行は変えない。bash が最初の入力の前に
# 全体を読み終えるので、動かしている途中でファイルが変わっても壊れない。
# ──────────────────────────────────────────────────────────────────────────

run_wizard() {

TOTAL_STAGES=1

banner "Stripe の設定"

# ── 例：実際の操作に置き換える ─────────────────────────────────────────────
stage "Stripe：API キー"
say "Stripe のテスト用のキーを、手元と CI で使えるようにします。"
open_url "https://dashboard.stripe.com/test/apikeys"
step "API キーの画面で、公開可能キー（pk_test_ で始まる）をコピーする。"
ask STRIPE_PUBLISHABLE_KEY "公開可能キーを貼り付ける:"
step "シークレットキーの行でキーを表示し、コピーする。"
ask_secret STRIPE_SECRET_KEY "シークレットキーを貼り付ける（画面には出ません）:"
write_env STRIPE_PUBLISHABLE_KEY "$STRIPE_PUBLISHABLE_KEY"
write_env STRIPE_SECRET_KEY "$STRIPE_SECRET_KEY"
set_secret STRIPE_SECRET_KEY "$STRIPE_SECRET_KEY"   # CI が使う
# ──────────────────────────────────────────────────────────────────────────

finish
}

run_wizard "$@"; exit
