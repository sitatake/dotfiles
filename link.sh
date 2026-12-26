#!/bin/bash

# どこから実行しても、このスクリプトのあるディレクトリを基準にする
dotfiles_dir=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P) || exit 1

files_and_paths=(
  ".zshrc:~/.zshrc"
  "nvim:~/.config/nvim"
  "ghostty/config:~/.config/ghostty/config"
  "zellij/config.kdl:~/.config/zellij/config.kdl"
  "mise/config.toml:~/.config/mise/config.toml"
  "claude/statusline-command.sh:~/.claude/statusline-command.sh"
)

# シンボリックリンクを作成する関数
create_symlink() {
  local source_file="$dotfiles_dir/$1"
  local destination_path="${2/#\~/$HOME}"

  local backup_file="${destination_path}.bak" # 退避先のファイル名

  if [ ! -e "$source_file" ]; then
    echo "Not found: $source_file" >&2
    return 1
  fi

  # すでに同じ実体を指していれば何もしない
  # （親ディレクトリごとリンクされている場合に、リポジトリ内の実体を退避してしまうのを防ぐ）
  if [ "$source_file" -ef "$destination_path" ]; then
    echo "Skipped: $destination_path (already linked)"
    return
  fi

  mkdir -p "$(dirname "$destination_path")"

  # 壊れたシンボリックリンクは -e では検出できないため -L も見る
  if [ -e "$destination_path" ] || [ -L "$destination_path" ]; then
    mv "$destination_path" "$backup_file"
  fi

  ln -s "$source_file" "$destination_path" # シンボリックリンクの作成
  echo "Linked: $source_file -> $destination_path"
}

for entry in "${files_and_paths[@]}"; do
  IFS=":" read -r source_file destination_path <<<"$entry"
  create_symlink "$source_file" "$destination_path"
done
