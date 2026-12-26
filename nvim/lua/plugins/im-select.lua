local is_mac = vim.fn.has("macunix") == 1

-- Linux では対応する IME フレームワークがある場合だけ有効にする（SSH 先のサーバーなどでは無効）
local function has_linux_im()
  for _, bin in ipairs({ "fcitx5-remote", "ibus", "fcitx-remote" }) do
    if vim.fn.executable(bin) == 1 then
      return true
    end
  end
  return false
end

return {
  "keaising/im-select.nvim",
  cond = is_mac or has_linux_im(),
  event = "InsertEnter",
  config = function()
    local opts = { set_previous_events = { "InsertEnter" } }
    if is_mac then
      opts.default_im_select = "com.apple.keylayout.ABC"
      opts.default_command = "macism"
    end
    -- Linux ではコマンドと入力メソッドをプラグインが自動判定する
    require("im_select").setup(opts)
  end,
}
