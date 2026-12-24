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
# 引数なしの zellij は一覧の最後（最後に作成した）セッションを開く。なければ新規作成
# 新しく始めるときは zellij -s <名前>
zellij() {
  local last
  if [[ $# -eq 0 && -z "$ZELLIJ" ]]; then
    last="$(command zellij list-sessions --short 2>/dev/null | tail -n 1)"
    [[ -n "$last" ]] && set -- attach "$last"
  fi
  command zellij "$@"
}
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
