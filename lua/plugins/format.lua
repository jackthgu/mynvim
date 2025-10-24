return {
  {
    "stevearc/conform.nvim",
    event = "BufWritePre",
    opts = {
      notify_on_error = false,
      format_on_save = function(bufnr)
        -- 대형 레포에서는 저장 포맷을 비활성하고 수동 <leader>f 사용을 추천
        return { timeout_ms = 1500, lsp_fallback = true }
      end,
      formatters_by_ft = {
        lua = { "stylua" },
        python = { "ruff_format" }, -- ruff format
        javascript = { "prettier" },
        typescript = { "prettier" },
        vue = { "prettier" },
        json = { "jq", "prettier" },
        yaml = { "prettier" },
        html = { "prettier" },
        css = { "prettier" },
        markdown = { "prettier" },
      },
    },
  },
}

