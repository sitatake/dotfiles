# dotfiles

macOS / Linux 用の個人 dotfiles。

## 含まれる設定

| ディレクトリ | ツール | 概要 |
|---|---|---|
| `.zshrc` | Zsh | シェル設定、エイリアス、プロンプト |
| `nvim/` | Neovim | LazyVim ベース、VSCode テーマ + 背景透過 |
| `ghostty/` | Ghostty | ターミナル設定、Cmd→Ctrl リマップ |
| `zellij/` | Zellij | マルチプレクサ、カスタムキーバインド |
| `mise/` | mise | ツールバージョン管理 |
| `claude/` | Claude Code | ステータスライン |

## セットアップ

```sh
bash ~/dotfiles/link.sh
```

各設定ファイルのシンボリックリンクを `~/.config/` 以下に作成する。既存ファイルは `.bak` にバックアップされる。

### Claude Code のステータスライン

`~/.claude/settings.json` はリポジトリに含めていないため、新しいマシンでは次の設定を手動で追加する（`jq` が必要）。

```json
"statusLine": {
  "type": "command",
  "command": "bash ~/.claude/statusline-command.sh",
  "padding": 0
}
```

## 主な依存ツール

[Homebrew](https://brew.sh/) 経由でインストール:

```sh
brew install zsh-completions zsh-autosuggestions zsh-syntax-highlighting zsh-git-prompt
brew install zellij zoxide fzf mise
```

その他: [Rust/cargo](https://rustup.rs/), [uv](https://docs.astral.sh/uv/), [pnpm](https://pnpm.io/)
