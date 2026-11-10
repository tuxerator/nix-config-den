function getHostname()
  local f = io.popen("hostname")
  local hostname = f:read("*a") or ""
  f:close()
  hostname = string.gsub(hostname, "\n$", "")
  return hostname
end

function getUsername()
  local f = io.popen("whoami")
  local username = f:read("*a") or ""
  f:close()
  username = string.gsub(username, "\n$", "")
  return username
end

local capabilities = vim.lsp.protocol.make_client_capabilities()
capabilities.textDocument.completion.completionItem.snippetSupport = true

return {
  {
    "neovim/nvim-lspconfig",
    dependencies = {
      "b0o/schemastore.nvim",
    },
    opts = {
      diagnostics = {
        virtual_text = false,
      },
      servers = {
        gopls = {},
        html = {},
        qmlls = {
          mason = false,
        },
        nixd = {
          mason = false,
          settings = {
            nixd = {
              nixpkgs = {
                expr = "import <nixpkgs> { }",
              },
              formatting = {
                command = { "nixfmt" },
              },
              options = {
                nixos = {
                  expr = '(builtins.getFlake ("git+file://" + toString ./.)).nixosConfigurations.'
                    .. getHostname()
                    .. ".options",
                },
                home_manager = {
                  expr = '(builtins.getFlake ("git+file://" + toString ./.)).homeConfigurations."'
                    .. getUsername()
                    .. "@"
                    .. getHostname()
                    .. '".options',
                },
              },
            },
          },
        },
        ltex_plus = {
          settings = {
            ltex = {
              language = "en-GB",
              completionEnabled = false,
              checkFrequency = "save",
              additionalRules = {
                enablePickyRules = true,
                motherTongue = "de-DE",
                languageModel = "~/.models/languageTool",
              },
            },
          },
        },
        glsl_analyzer = {
          mason = false,
        },
        neocmake = {
          mason = false,
          neocmake = {
            capabilities = capabilities,
            single_file_support = true,
          },
        },
        clangd = {
          mason = false,
          clangd = {
            keys = {
              { "<leader>ch", "<cmd>ClangdSwitchSourceHeader<cr>", desc = "Switch Source/Header (C/C++)" },
            },
            root_dir = function(fname)
              return require("lspconfig.util").root_pattern(
                "Makefile",
                "configure.ac",
                "configure.in",
                "config.h.in",
                "meson.build",
                "meson_options.txt",
                "build.ninja"
              )(fname) or require("lspconfig.util").root_pattern(
                "compile_commands.json",
                "compile_flags.txt"
              )(fname) or require("lspconfig.util").find_git_ancestor(fname)
            end,
            capabilities = {
              offsetEncoding = { "utf-16" },
            },
            cmd = {
              "clangd",
              "--background-index",
              "--clang-tidy",
              "--header-insertion=iwyu",
              "--completion-style=detailed",
              "--function-arg-placeholders",
              "--fallback-style=llvm",
            },
            init_options = {
              usePlaceholders = true,
              completeUnimported = true,
              clangdFileStatus = true,
            },
          },
        },
        tinymist = {
          mason = false,
          settings = {
            exportPdf = "onSave",
            outputPath = "$root/target/$dir/$name",
            formatterMode = "typstyle",
            projectResolution = "lockDatabase",
            preview = {
              browsing = { args = { "--data-plane-host=127.0.0.1:0", "--invert-colors=never", "--open" } },
            },
          },
          on_attach = function(client, bufnr)
            vim.keymap.set("n", "<leader>tp", function()
              client:exec_cmd({
                title = "pin",
                command = "tinymist.pinMain",
                arguments = { vim.api.nvim_buf_get_name(0) },
              }, { bufnr = bufnr })
            end, { desc = "[T]inymist [P]in", noremap = true })

            vim.keymap.set("n", "<leader>tu", function()
              client:exec_cmd({
                title = "unpin",
                command = "tinymist.pinMain",
                arguments = { vim.v.null },
              }, { bufnr = bufnr })
            end, { desc = "[T]inymist [U]npin", noremap = true })
          end,
          on_init = function(client, _)
            local function handler(err, res)
              if err then
                return vim.notify(err.code .. ": " .. err.message, vim.log.levels.ERROR)
              end
              -- If exporting, show the string result; else, show the table for inspection
              vim.notify(export_type and res or vim.inspect(res), vim.log.levels.INFO)
            end

            client:exec_cmd({
              title = "Start Preview",
              command = "tinymist.startDefaultPreview",
              arguments = {},
            }, {}, handler)
          end,
        },
        pylsp = {},
      },
      setup = {
        clangd = function(_, opts)
          local clangd_ext_opts = LazyVim.opts("clangd_extensions.nvim")
          require("clangd_extensions").setup(vim.tbl_deep_extend("force", clangd_ext_opts or {}, { server = opts }))
          return false
        end,
      },
    },
  },
}
