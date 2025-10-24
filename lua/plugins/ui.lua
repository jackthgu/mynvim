return {
  -- 테마
  {
    "catppuccin/nvim",
    name = "catppuccin",
    priority = 1000,
    opts = {
      integrations = {
        gitsigns = true, treesitter = true, telescope = true, which_key = true,
        neotree = true, cmp = true, notify = true, noice = true,
        native_lsp = { enabled = true },
      },
    },
  },

  -- 아이콘
  { "nvim-tree/nvim-web-devicons", lazy = true },

  -- 상태줄
  {
    "nvim-lualine/lualine.nvim",
    event = "VeryLazy",
    opts = {
      options = { theme = "catppuccin", globalstatus = true },
      sections = {
        lualine_a = { "mode" },
        lualine_b = { "branch", "diff", "diagnostics" },
        lualine_c = { { "filename", path = 1 } },
        lualine_x = { "encoding", "fileformat", "filetype" },
        lualine_y = { "progress" },
        lualine_z = { "location" },
      },
    },
  },

  -- 버퍼라인(원하면 주석 해제)
  {
    "akinsho/bufferline.nvim",
    event = "VeryLazy",
    opts = { options = { diagnostics = "nvim_lsp", separator_style = "slant" } },
  },

  -- 메시지/입력 UI 개선
  {
    "folke/noice.nvim",
    event = "VeryLazy",
    dependencies = { "MunifTanjim/nui.nvim", "rcarriga/nvim-notify" },
    opts = { presets = { command_palette = true, lsp_doc_border = true } },
  },

  -- 입력 UI 개선(선택)
  { "stevearc/dressing.nvim", event = "VeryLazy" },

  -- 키헬퍼
  {
    "folke/which-key.nvim",
    event = "VeryLazy",
    opts = { preset = "modern", icons = { rules = false } },
  },
}

