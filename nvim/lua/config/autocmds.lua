-- Autocmds are automatically loaded on the VeryLazy event
-- Default autocmds that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/autocmds.lua
--
-- Add any additional autocmds here
-- with `vim.api.nvim_create_autocmd`
--
-- Or remove existing autocmds by their group name (which is prefixed with `lazyvim_` for the defaults)
-- e.g. vim.api.nvim_del_augroup_by_name("lazyvim_wrap_spell")

-- カーソルの縦横ハイライトを薄い黄色にする（カラースキーム切替後も維持）
local function set_cursor_highlight()
  local color = "#55502a" -- 薄い黄色（透過ダーク背景向け。明るすぎる場合はここを調整）
  vim.api.nvim_set_hl(0, "CursorLine", { bg = color })
  vim.api.nvim_set_hl(0, "CursorColumn", { bg = color })
end

vim.api.nvim_create_autocmd("ColorScheme", {
  group = vim.api.nvim_create_augroup("cursor_highlight", { clear = true }),
  callback = set_cursor_highlight,
})
set_cursor_highlight()

-- markdown の spell チェックを無効化する
-- LazyVim の lazyvim_wrap_spell autocmd が spell=true / spelllang=en にするため、
-- 日本語の文章がすべて綴り間違い扱いになり赤い波線が引かれる。
-- この autocmd は LazyVim のものより後に登録されるため、こちらの spell=false が勝つ。
-- wrap は LazyVim の設定のまま残る。他のファイルタイプでも消したい場合は pattern に追加する。
vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("disable_markdown_spell", { clear = true }),
  pattern = { "markdown", "markdown.mdx" },
  callback = function()
    vim.opt_local.spell = false
  end,
})
