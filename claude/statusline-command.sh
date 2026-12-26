#!/bin/bash
# statusline-command.sh
# 2行構成のステータスライン:
# 1行目: 現在のディレクトリ | ブランチ名 | git追加/削除行数 | モデル名
# 2行目: コンテキスト | 5時間 | 7日間 の使用率（プログレスバー）とリセット時刻

input=$(cat)
current_dir=$(echo "$input" | jq -r '.workspace.current_dir // .cwd // ""')
model_name=$(echo "$input" | jq -r '.model.display_name // "Unknown"')

# ---- ANSI カラー定義（True Color）----
COLOR_GREEN=$'\033[38;2;151;201;195m'
COLOR_YELLOW=$'\033[38;2;229;192;123m'
COLOR_RED=$'\033[38;2;224;108;117m'
COLOR_GRAY=$'\033[38;2;74;88;92m'
COLOR_LIGHT=$'\033[38;2;171;178;191m'
COLOR_RESET=$'\033[0m'
COLOR_BOLD=$'\033[1m'

# 使用率に応じた色を返す関数
usage_color() {
  local pct=$1
  if [ "$pct" -ge 80 ]; then
    printf "%s" "$COLOR_RED"
  elif [ "$pct" -ge 50 ]; then
    printf "%s" "$COLOR_YELLOW"
  else
    printf "%s" "$COLOR_GREEN"
  fi
}

# コンテキスト使用率の色を返す関数
# レートリミットとは別基準: 30%を超えたら黄色、80%以上で赤
context_color() {
  local pct=$1
  if [ "$pct" -ge 80 ]; then
    printf "%s" "$COLOR_RED"
  elif [ "$pct" -gt 30 ]; then
    printf "%s" "$COLOR_YELLOW"
  else
    printf "%s" "$COLOR_GREEN"
  fi
}

# プログレスバーを生成する関数（10セグメント）
progress_bar() {
  local pct=$1
  local filled=$(( pct * 10 / 100 ))
  local bar=""
  for i in $(seq 1 10); do
    if [ "$i" -le "$filled" ]; then
      bar="${bar}▰"
    else
      bar="${bar}▱"
    fi
  done
  printf "%s" "$bar"
}

# ---- 1行目: モデル名 ----
effort_level=$(echo "$input" | jq -r '.effort.level // empty')
if [ -z "$effort_level" ]; then
  # 入力に無い場合は settings.json の effortLevel を使い、それも無ければ "-"
  effort_level=$(jq -r '.effortLevel // empty' "$HOME/.claude/settings.json" 2>/dev/null)
  [ -z "$effort_level" ] && effort_level="-"
fi
model_display="$model_name ($effort_level)"

# ---- 2行目: コンテキスト使用率 ----
ctx_pct_raw=$(echo "$input" | jq -r '.context_window.used_percentage // empty')
if [ -n "$ctx_pct_raw" ]; then
  ctx_pct=$(printf "%.0f" "$ctx_pct_raw" 2>/dev/null || echo "${ctx_pct_raw%.*}")
else
  ctx_pct=0
fi
ctx_color=$(context_color "$ctx_pct")

# ---- 1行目: git 追加/削除行数 ----
git_diff_info=""
if [ -n "$current_dir" ] && cd "$current_dir" 2>/dev/null && GIT_OPTIONAL_LOCKS=0 git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  git_branch=$(GIT_OPTIONAL_LOCKS=0 git symbolic-ref --short HEAD 2>/dev/null \
    || GIT_OPTIONAL_LOCKS=0 git rev-parse --short HEAD 2>/dev/null)

  # 追加/削除行数（ステージ済み + 未ステージ合計）
  # git lfs を起動しないように LFS フィルタを無効化する
  no_lfs=(-c filter.lfs.clean= -c filter.lfs.smudge= -c filter.lfs.process= -c filter.lfs.required=false)
  diff_stat=$(GIT_OPTIONAL_LOCKS=0 git "${no_lfs[@]}" diff --numstat 2>/dev/null)
  staged_stat=$(GIT_OPTIONAL_LOCKS=0 git "${no_lfs[@]}" diff --cached --numstat 2>/dev/null)
  added=0
  deleted=0
  while IFS=$'\t' read -r a d _; do
    [[ "$a" =~ ^[0-9]+$ ]] && added=$(( added + a ))
    [[ "$d" =~ ^[0-9]+$ ]] && deleted=$(( deleted + d ))
  done <<< "$diff_stat"
  while IFS=$'\t' read -r a d _; do
    [[ "$a" =~ ^[0-9]+$ ]] && added=$(( added + a ))
    [[ "$d" =~ ^[0-9]+$ ]] && deleted=$(( deleted + d ))
  done <<< "$staged_stat"

  git_diff_info="+${added}/-${deleted}"
  branch_info="$git_branch"
else
  git_diff_info="+0/-0"
  branch_info="no-git"
fi

# ---- レートリミット情報の取得（入力JSONから）----
FIVE_HOUR_PCT=0
SEVEN_DAY_PCT=0
FIVE_HOUR_RESET=""
SEVEN_DAY_RESET=""

# UNIXエポック秒を JST で整形する関数（GNU date と macOS の BSD date で書式が異なる）
format_epoch() {
  if [ "$(uname)" = "Darwin" ]; then
    TZ="Asia/Tokyo" date -r "$1" "$2" 2>/dev/null
  else
    TZ="Asia/Tokyo" date -d "@$1" "$2" 2>/dev/null
  fi
}

# resets_at (UNIXエポック秒) を JST のローカル時刻に変換して表示用文字列を作る関数
# ・分単位まで正確に表示する（従来は時単位に切り捨てていたため最大59分のズレが出ていた）
# ・当日中なら "H:MM"、日付が変わる場合は "M/D H:MM" 形式（時は0埋めなし、分は2桁固定）
format_reset_time() {
  local epoch="$1"
  [ -z "$epoch" ] && return
  # 現在時刻とリセット時刻を同じ基準（JSTの日付）で比較する
  local today_ymd reset_ymd
  today_ymd=$(TZ="Asia/Tokyo" date "+%Y-%m-%d" 2>/dev/null)
  reset_ymd=$(format_epoch "$epoch" "+%Y-%m-%d")
  [ -z "$reset_ymd" ] && return
  if [ "$reset_ymd" = "$today_ymd" ]; then
    format_epoch "$epoch" "+%-H:%M"
  else
    format_epoch "$epoch" "+%-m/%-d %-H:%M"
  fi
}

# Claude Codeが渡す入力JSONのrate_limitsを使用
fh_pct_raw=$(echo "$input" | jq -r '.rate_limits.five_hour.used_percentage // empty' 2>/dev/null)
if [ -n "$fh_pct_raw" ]; then
  FIVE_HOUR_PCT=$(printf "%.0f" "$fh_pct_raw" 2>/dev/null || echo "0")
fi
fh_reset_epoch=$(echo "$input" | jq -r '.rate_limits.five_hour.resets_at // empty' 2>/dev/null)
if [ -n "$fh_reset_epoch" ]; then
  FIVE_HOUR_RESET=$(format_reset_time "$fh_reset_epoch")
fi

sd_pct_raw=$(echo "$input" | jq -r '.rate_limits.seven_day.used_percentage // empty' 2>/dev/null)
if [ -n "$sd_pct_raw" ]; then
  SEVEN_DAY_PCT=$(printf "%.0f" "$sd_pct_raw" 2>/dev/null || echo "0")
fi
sd_reset_epoch=$(echo "$input" | jq -r '.rate_limits.seven_day.resets_at // empty' 2>/dev/null)
if [ -n "$sd_reset_epoch" ]; then
  SEVEN_DAY_RESET=$(format_reset_time "$sd_reset_epoch")
fi

# パーセント値が数値でなければ0にする
[[ "$FIVE_HOUR_PCT" =~ ^[0-9]+$ ]] || FIVE_HOUR_PCT=0
[[ "$SEVEN_DAY_PCT" =~ ^[0-9]+$ ]] || SEVEN_DAY_PCT=0

# ---- 出力 ----
GRAY_SEP="${COLOR_GRAY} │ ${COLOR_RESET}"

fh_color=$(usage_color "$FIVE_HOUR_PCT")
sd_color=$(usage_color "$SEVEN_DAY_PCT")

# 1行目: ディレクトリ（ホーム配下は ~ に省略）、git 情報、モデル名
dir_display="$current_dir"
if [[ "$current_dir" == "$HOME" || "$current_dir" == "$HOME"/* ]]; then
  dir_display="~${current_dir#"$HOME"}"
fi
printf "${COLOR_LIGHT}📁 %s${COLOR_RESET}" "$dir_display"
printf "%s" "$GRAY_SEP"
printf "${COLOR_GREEN}🔀 %s${COLOR_RESET}" "$branch_info"
printf "%s" "$GRAY_SEP"
printf "${COLOR_GREEN}✏️  %s${COLOR_RESET}" "$git_diff_info"
printf "%s" "$GRAY_SEP"
printf "${COLOR_BOLD}🤖 %s${COLOR_RESET}" "$model_display"
printf "\n"

# 2行目: コンテキスト、5時間 / 7日間レートリミットとリセット時刻（JST）
printf "📊 ctx ${ctx_color}%s %d%%${COLOR_RESET}" "$(progress_bar "$ctx_pct")" "$ctx_pct"
printf "%s" "$GRAY_SEP"
printf "⏱ 5h ${fh_color}%s %d%%${COLOR_RESET}" "$(progress_bar "$FIVE_HOUR_PCT")" "$FIVE_HOUR_PCT"
[ -n "$FIVE_HOUR_RESET" ] && printf " ${COLOR_LIGHT}↻ %s${COLOR_RESET}" "$FIVE_HOUR_RESET"
printf "%s" "$GRAY_SEP"
printf "📅 7d ${sd_color}%s %d%%${COLOR_RESET}" "$(progress_bar "$SEVEN_DAY_PCT")" "$SEVEN_DAY_PCT"
[ -n "$SEVEN_DAY_RESET" ] && printf " ${COLOR_LIGHT}↻ %s${COLOR_RESET}" "$SEVEN_DAY_RESET"
printf "\n"
