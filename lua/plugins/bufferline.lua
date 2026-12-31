--[[
-- File: bufferline.lua
-- Description: VSCode-style top buffer tab bar via bufferline.nvim.
-- Design: Shows open buffers aligned with <S-h>/<S-l>, modified indicators,
--         LSP diagnostic badges, and an offset for nvim-tree.
--]]

return {
    {
        "akinsho/bufferline.nvim",
        dependencies = { "nvim-tree/nvim-web-devicons" },
        event = "VeryLazy",
        keys = {
            { "<S-h>", "<cmd>BufferLineCyclePrev<cr>", desc = "Prev Buffer" },
            { "<S-l>", "<cmd>BufferLineCycleNext<cr>", desc = "Next Buffer" },
            { "<leader>bp", "<cmd>BufferLineTogglePin<cr>", desc = "Toggle Pin Buffer" },
            { "<leader>bo", "<cmd>BufferLineCloseOthers<cr>", desc = "Close Other Buffers" },
        },
        opts = {
            options = {
                mode = "buffers",
                diagnostics = "nvim_lsp",
                modified_icon = "●",
                show_close_icon = false,
                show_buffer_close_icons = true,
                always_show_bufferline = true,
                separator_style = "thin",
                offsets = {
                    {
                        filetype = "NvimTree",
                        text = "File Explorer",
                        highlight = "Directory",
                        text_align = "left",
                        separator = true,
                    },
                },
            },
        },
    },
}
