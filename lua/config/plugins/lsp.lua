return {
    {
        "neovim/nvim-lspconfig",
        dependencies = {
            'saghen/blink.cmp',
            {
                "folke/lazydev.nvim",
                ft = "lua", -- only load on lua files
                opts = {
                    library = {
                        -- See the configuration section for more details
                        -- Load luvit types when the `vim.uv` word is found
                        { path = "${3rd}/luv/library", words = { "vim%.uv" } },
                    },
                },
            },
        },
        config = function()
            local capabilities = require('blink.cmp').get_lsp_capabilities()

            vim.lsp.config['lua_ls'] = {
                cmd = { 'lua-language-server' },
                filetypes = { 'lua' },
                root_markers = { { '.luarc.json', '.luarc.jsonc' }, '.git' },
                settings = {
                    Lua = {
                        runtime = {
                            version = 'LuaJIT',
                        }
                    }
                },
                capabilities = capabilities
            }
            vim.lsp.enable('lua_ls')

            vim.lsp.config.clangd = {
                cmd = {
                    'clangd',
                    '--clang-tidy',
                    '--background-index',
                    '--offset-encoding=utf-8',
                },
                root_markers = { '.clangd', 'compile_commands.json' },
                filetypes = { 'c', 'cpp' },
                capabilities = capabilities
            }

            vim.lsp.enable('clangd')

            vim.api.nvim_create_autocmd('LspAttach', {
                callback = function(args)
                    local client = vim.lsp.get_client_by_id(args.data.client_id)
                    if not client then return end

                    local map = function(keys, func, desc, mode)
                        mode = mode or 'n'
                        vim.keymap.set(mode, keys, func, { buffer = args.buf, desc = 'LSP: ' .. desc })
                    end

                    map('grn', vim.lsp.buf.rename, '[R]e[n]ame')

                    map('gra', vim.lsp.buf.code_action, '[G]oto Code [A]ction', { 'n', 'x' })

                    map('grr', require('telescope.builtin').lsp_references, '[G]oto [R]eferences')

                    map('gri', require('telescope.builtin').lsp_implementations, '[G]oto [I]mplementation')

                    map('grd', require('telescope.builtin').lsp_definitions, '[G]oto [D]efinition')

                    map('grD', vim.lsp.buf.declaration, '[G]oto [D]eclaration')

                    map('gO', require('telescope.builtin').lsp_document_symbols, 'Open Document Symbols')

                    map('gW', require('telescope.builtin').lsp_dynamic_workspace_symbols, 'Open Workspace Symbols')

                    map('grt', require('telescope.builtin').lsp_type_definitions, '[G]oto [T]ype Definition')

                    if client:supports_method('textDocument/formatting') then
                        vim.api.nvim_create_autocmd("BufWritePre", {
                            buffer = args.buf,
                            callback = function()
                                vim.lsp.buf.format({ bufnr = args.buf, id = client.id })
                            end,
                        })
                    end
                end,
            })
        end,
    }
}
