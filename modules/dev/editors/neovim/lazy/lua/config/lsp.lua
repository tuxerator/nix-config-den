-- Always-loaded LSP setup (required from config.lazy).
-- Native vim.lsp (Neovim 0.11+): server configs live in lsp/*.lua on the runtimepath.
vim.lsp.enable({ "lua_ls", "nixd" })

-- Diagnostics render inline via tiny-inline-diagnostic; no virtual text.
vim.diagnostic.config({ virtual_text = false })
