--[[
-- File: formatting.lua
-- Description: Code formatting configuration via conform.nvim.
-- Design: Manual formatting via <leader>cf using project-local configs (e.g. .clang-format),
--         falling back to LSP formatting when no external formatter is available.
--]]

return {
    {
        "stevearc/conform.nvim",
        cmd = { "ConformInfo" },
        keys = {
            {
                "<leader>cf",
                function()
                    require("conform").format({ async = true, lsp_format = "fallback" })
                end,
                mode = { "n", "v" },
                desc = "Format Buffer / Selection",
            },
        },
        opts = {
            formatters_by_ft = {
                cpp = { "clang-format" },
                c = { "clang-format" },
                rust = { "rustfmt" },
                lua = { "stylua" },
            },
        },
    },
}
