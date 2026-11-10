return {
  "chomosuke/typst-preview.nvim",
  ft = { "typst", "typ" },
  opts = {
    dependencies_bin = { ["tinymist"] = "tinymist" },
    open_cmd = "firefox -new-window %s",
    get_root = function(path_of_main_file)
      local tinymist = vim.lsp.get_clients({})
      vim.notify(tinymist[0].settings)
      return tinymist[0].root_dir
    end,
  },
}
