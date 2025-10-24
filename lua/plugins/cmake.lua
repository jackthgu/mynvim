return {
  {
    "Civitasv/cmake-tools.nvim",
    lazy = true,
    init = function()
      -- CMakeLists.txt가 있으면 자동 로드
      local function check()
        local cwd = vim.uv.cwd()
        if vim.fn.filereadable(cwd .. "/CMakeLists.txt") == 1 then
          require("lazy").load({ plugins = { "Civitasv/cmake-tools.nvim" } })
        end
      end
      check()
      vim.api.nvim_create_autocmd("DirChanged", { callback = check })
    end,
    opts = {
      cmake_command = "cmake",
      cmake_generate_options = { "-DCMAKE_EXPORT_COMPILE_COMMANDS=1" },
      cmake_build_directory = "build",
      cmake_soft_link_compile_commands = true,
      cmake_regenerate_on_save = true,
    },
    keys = {
      { "<leader>cb", "<cmd>CMakeBuild<cr>", desc = "CMake Build" },
      { "<leader>cc", "<cmd>CMakeGenerate<cr>", desc = "CMake Configure" },
      { "<leader>cr", "<cmd>CMakeRun<cr>", desc = "CMake Run" },
      { "<leader>cd", "<cmd>CMakeDebug<cr>", desc = "CMake Debug (DAP)" },
    },
  },
}

