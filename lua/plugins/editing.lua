return {
  -- Treesitter
  {
    "nvim-treesitter/nvim-treesitter",
    build = ":TSUpdate",
    event = { "BufReadPost", "BufNewFile" },
    opts = {
      highlight = { enable = true },
      indent = { enable = true },
      ensure_installed = {
        "c","cpp","cmake","make","lua","python","bash","json","yaml","toml","regex","markdown","markdown_inline",
        "javascript","typescript","tsx","html","css","vue","go","rust","query"
      },
    },
    config = function(_, opts)
      require("nvim-treesitter.configs").setup(opts)
    end,
  },
  -- 상단 컨텍스트 라인
  { "nvim-treesitter/nvim-treesitter-context", event = "VeryLazy", opts = { max_lines = 3, mode = "cursor" } },
  -- 자동 태그(HTML/JSX/Vue)
  { "windwp/nvim-ts-autotag", event = "VeryLazy", opts = {} },

  -- 코멘트 토글
  { "numToStr/Comment.nvim", event = "VeryLazy", opts = {} },

  -- 서라운드 조작
  { "kylechui/nvim-surround", event = "VeryLazy", opts = {} },

  -- 인덴트 가이드
  { "lukas-reineke/indent-blankline.nvim", main = "ibl", event = "VeryLazy", opts = {} },

  -- 자동 괄호
  { "windwp/nvim-autopairs", event = "InsertEnter", opts = { fast_wrap = {} } },
}

