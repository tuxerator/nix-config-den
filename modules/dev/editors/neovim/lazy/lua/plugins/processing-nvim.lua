return {
  "sophieforrest/processing.nvim",
  -- This plugin is already lazy-loaded.
  lazy = false,
  -- Recommended.
  version = "^1",

  init = function()
    vim.g.processing_nvim = {
      lsp = {
        -- The command to use for processing-lsp. This needs to be created
        -- manually as processing doesn't bundle their LSP as a separate package.
        -- This generally involves editing the processing wrapper script.
        -- This will not start the LSP if set to nil.
        ---@type string[]|nil|fun(dispatchers: vim.lsp.rpc.Dispatchers): vim.lsp.rpc.PublicClient
        cmd = { "processing-lsp" },
        -- Example: cmd = { "processing-lsp" }
      },
    }
  end,
}
