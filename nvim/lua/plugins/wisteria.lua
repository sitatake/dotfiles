return {
  "xiyaowong/transparent.nvim",
  opts = {
    -- デフォルトの透過対象から CursorLine / CursorLineNr を除外
    -- （カーソル位置ハイライトが透過で消えてしまうのを防ぐ）
    groups = {
      "Normal",
      "NormalNC",
      "Comment",
      "Constant",
      "Special",
      "Identifier",
      "Statement",
      "PreProc",
      "Type",
      "Underlined",
      "Todo",
      "String",
      "Function",
      "Conditional",
      "Repeat",
      "Operator",
      "Structure",
      "LineNr",
      "NonText",
      "SignColumn",
      "StatusLine",
      "StatusLineNC",
      "EndOfBuffer",
    },
  },
}
