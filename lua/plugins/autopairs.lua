--[[
-- File: autopairs.lua
-- Description: Automatic bracket and quote pairing via nvim-autopairs.
-- Design: Loads on InsertEnter and integrates with nvim-cmp confirm_done.
--]]

return {
    {
        "windwp/nvim-autopairs",
        event = "InsertEnter",
        config = function()
            require("nvim-autopairs").setup({
                check_ts = true,
            })

            local ok_cmp, cmp = pcall(require, "cmp")
            if ok_cmp then
                local cmp_autopairs = require("nvim-autopairs.completion.cmp")
                cmp.event:on("confirm_done", cmp_autopairs.on_confirm_done())
            end
        end,
    },
}
