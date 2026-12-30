--[[
-- File: lsp.lua
-- Description: Language Server Protocol (LSP) and Autocomplete configuration.
-- Design: Integrates Mason for server installs, nvim-lspconfig, and nvim-cmp.
--]]

return {
    -- LSP Configuration & Plugins
    {
        "neovim/nvim-lspconfig",
        event = { "BufReadPost", "BufNewFile" },
        dependencies = {
            -- Automatically install LSPs to stdpath for neovim
            "williamboman/mason.nvim",
            "williamboman/mason-lspconfig.nvim",
            -- Autocompletion engine and sources
            {
                "hrsh7th/nvim-cmp",
                -- Pin before #2219 (2ffe79f), which broke TextChangedI trigger on
                -- first char after entering insert mode / moving cursor / backspace.
                commit = "7d850f3daf38462c4760adae9cfdbd3417bbc01c",
            },
            "hrsh7th/cmp-nvim-lsp",
            "hrsh7th/cmp-buffer",
            "hrsh7th/cmp-path",
            "L3MON4D3/LuaSnip",
            "saadparwaiz1/cmp_luasnip",
        },
        config = function()
            -- Set up Mason
            require("mason").setup()
            require("mason-lspconfig").setup({
                ensure_installed = { "lua_ls", "clangd", "rust_analyzer" }, -- Install Lua, C++, and Rust language servers by default
            })

            -- Bind LSP keymaps on server attach (Neovim 0.11+ best practice)
            vim.api.nvim_create_autocmd("LspAttach", {
                callback = function(args)
                    local bufnr = args.buf
                    local nmap = function(keys, func, desc)
                        vim.keymap.set("n", keys, func, { buffer = bufnr, desc = desc })
                    end

                    nmap("gd", vim.lsp.buf.definition, "Goto Definition")
                    nmap("gD", vim.lsp.buf.declaration, "Goto Declaration")
                    nmap("gr", require("telescope.builtin").lsp_references, "Goto References")
                    nmap("gI", vim.lsp.buf.implementation, "Goto Implementation")
                    nmap("K", vim.lsp.buf.hover, "Hover Documentation")
                    nmap("<leader>rn", vim.lsp.buf.rename, "Rename Symbol")
                    nmap("<leader>ca", vim.lsp.buf.code_action, "Code Action")
                    nmap("<leader>d", vim.diagnostic.open_float, "Show Line Diagnostics")

                    local client = vim.lsp.get_client_by_id(args.data.client_id)
                    if client and client.name == "clangd" then
                        nmap("<leader>ch", function()
                            local params = vim.lsp.util.make_text_document_params(bufnr)
                            client:request("textDocument/switchSourceHeader", params, function(err, result)
                                if err then
                                    vim.notify("switchSourceHeader failed: " .. tostring(err), vim.log.levels.ERROR)
                                    return
                                end
                                if not result then
                                    vim.notify("Corresponding source/header not found", vim.log.levels.INFO)
                                    return
                                end
                                vim.cmd.edit(vim.uri_to_fname(result))
                            end, bufnr)
                        end, "Switch Source/Header")
                    end
                end,
            })

            -- Setup nvim-cmp capabilities (explicitly merge since default_capabilities ignores its arg)
            local capabilities = vim.tbl_deep_extend(
                "force",
                vim.lsp.protocol.make_client_capabilities(),
                require("cmp_nvim_lsp").default_capabilities()
            )

            -- Configure and enable servers using Neovim 0.11+ native APIs to avoid deprecation warnings
            require("lspconfig")
            
            vim.lsp.config("lua_ls", {
                capabilities = capabilities,
            })
            vim.lsp.enable("lua_ls")
            
            vim.lsp.config("clangd", {
                capabilities = capabilities,
                cmd = {
                    "clangd",
                    "--background-index",
                    "--completion-style=detailed",
                    "--header-insertion=never",
                },
            })
            vim.lsp.enable("clangd")
            
            vim.lsp.config("rust_analyzer", {
                capabilities = capabilities,
            })
            vim.lsp.enable("rust_analyzer")

            -- Setup autocompletion config
            local cmp = require("cmp")
            local luasnip = require("luasnip")

            -- Drop stale snippet jump sessions when leaving or editing outside the region
            luasnip.config.set_config({
                region_check_events = "InsertEnter",
                delete_check_events = "TextChanged,InsertLeave",
            })

            cmp.setup({
                snippet = {
                    expand = function(args)
                        luasnip.lsp_expand(args.body)
                    end,
                },
                mapping = cmp.mapping.preset.insert({
                    ["<C-d>"] = cmp.mapping.scroll_docs(-4),
                    ["<C-f>"] = cmp.mapping.scroll_docs(4),
                    ["<C-Space>"] = cmp.mapping.complete(),
                    ["<CR>"] = cmp.mapping.confirm({
                        behavior = cmp.ConfirmBehavior.Insert,
                        select = false,
                    }),
                    ["<Tab>"] = cmp.mapping(function(fallback)
                        if cmp.visible() then
                            cmp.select_next_item()
                        elseif luasnip.expand_or_jumpable() then
                            luasnip.expand_or_jump()
                        else
                            fallback()
                        end
                    end, { "i", "s" }),
                    ["<S-Tab>"] = cmp.mapping(function(fallback)
                        if cmp.visible() then
                            cmp.select_prev_item()
                        elseif luasnip.jumpable(-1) then
                            luasnip.jump(-1)
                        else
                            fallback()
                        end
                    end, { "i", "s" }),
                }),
                formatting = {
                    format = function(entry, vim_item)
                        local source_labels = {
                            nvim_lsp = "[LSP]",
                            luasnip = "[Snip]",
                            path = "[Path]",
                            buffer = "[Buf]",
                        }
                        vim_item.menu = source_labels[entry.source.name] or ("[" .. entry.source.name .. "]")
                        return vim_item
                    end,
                },
                sources = cmp.config.sources({
                    { name = "nvim_lsp" },
                    { name = "luasnip" },
                    { name = "path" },
                }, {
                    { name = "buffer" },
                }),
            })
        end,
    },
}
