zstyle ":completion:*:commands" rehash 1
autoload -Uz colors && colors
typeset -U path PATH
path=(
  /opt/homebrew/bin(N-/)
  /opt/homebrew/sbin(N-/)
  /usr/bin
  /usr/sbin
  /bin
  /sbin
  /usr/local/bin(N-/)
  /usr/local/sbin(N-/)
  /Library/Apple/usr/bin
)
if type brew &>/dev/null; then
  FPATH=$(brew --prefix)/share/zsh-completions:$FPATH
  source $(brew --prefix)/share/zsh-autosuggestions/zsh-autosuggestions.zsh
  autoload -Uz compinit && compinit
fi
source $(brew --prefix)/opt/zsh-git-prompt/zshrc.sh
alias python='python3'
alias l='ls -a'
alias ll='ls -al'
alias m='mise run'
alias pn='pnpm'
alias pnx='pnpm dlx'

git_prompt() {
  if [ "$(git rev-parse --is-inside-work-tree 2> /dev/null)" = true ]; then
    PROMPT="%F{034}%n%f:%F{033}%~%f $(git_super_status)"$'\n'"%# "
  else
    PROMPT="%F{034}%n%f:%F{033}%~%f "$'\n'"%# "
  fi
}

precmd() {
  git_prompt
}
source $HOME/.cargo/env

. "$HOME/.local/bin/env"
eval "$(uv generate-shell-completion zsh)"
eval "$(uvx --generate-shell-completion zsh)"

# pnpm
export PNPM_HOME="/Users/takeshitadaichi/Library/pnpm"
case ":$PATH:" in
  *":$PNPM_HOME/bin:"*) ;;
  *) export PATH="$PNPM_HOME/bin:$PNPM_HOME:$PATH" ;;
esac
# pnpm end

# Added by Antigravity
export PATH="/Users/takeshitadaichi/.antigravity/antigravity/bin:$PATH"
source /opt/homebrew/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
# 引数なしの zellij は最後に使ったセッションを開く
# 記録がない・消えている場合は最後に作成したもの、1つもなければ新規作成
# 新しく始めるときは zellij -s <名前>
_zellij_last_file="${XDG_STATE_HOME:-$HOME/.local/state}/zellij-last-session"
_zellij_record() {
  mkdir -p "${_zellij_last_file:h}" && print -r -- "$1" >| "$_zellij_last_file"
}
zellij() {
  local last
  local -a sessions
  if [[ $# -eq 0 && -z "$ZELLIJ" ]]; then
    sessions=("${(@f)$(command zellij list-sessions --short 2>/dev/null)}")
    [[ -r "$_zellij_last_file" ]] && last="$(<"$_zellij_last_file")"
    [[ -n "$last" && ${sessions[(Ie)$last]} -gt 0 ]] || last="${sessions[-1]}"
    [[ -n "$last" ]] && set -- attach "$last"
  fi
  # 名前を指定して入ったときも「使った」として記録する
  [[ "$1" == (attach|a) && $# -ge 2 && "${@[-1]}" != -* ]] && _zellij_record "${@[-1]}"
  command zellij "$@"
}
# Zellij 内では、シェルを開いたときとコマンドを実行したときに記録する
if [[ -n "$ZELLIJ_SESSION_NAME" && -t 0 ]]; then
  _zellij_record_current() { _zellij_record "$ZELLIJ_SESSION_NAME" }
  _zellij_record_current
  autoload -Uz add-zsh-hook
  add-zsh-hook preexec _zellij_record_current
fi
eval "$(zoxide init zsh --cmd cd)"
export FZF_DEFAULT_OPTS="--style full --preview 'fzf-preview.sh {}' --bind 'focus:transform-header:file --brief {}'"
source <(fzf --zsh)

# enable comment n command line
setopt interactivecomments

# bun completions
[ -s "/Users/takeshitadaichi/.bun/_bun" ] && source "/Users/takeshitadaichi/.bun/_bun"

# bun
export BUN_INSTALL="$HOME/.bun"
export PATH="$BUN_INSTALL/bin:$PATH"
