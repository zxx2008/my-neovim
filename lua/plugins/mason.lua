return {
    "mason-org/mason.nvim",
    event = "VeryLazy",
    dependencies = {
        "mason-org/mason-lspconfig.nvim",
    },
    opts = {},
    config = function(_, opts)
        require("mason").setup(opts)
        local registry = require("mason-registry")

        local function setup(name, config)
            local success, package = pcall(registry.get_package, name)
            if success and not package:is_installed() then
                package:install()
            end

            local lsp = require("mason-lspconfig").get_mappings().package_to_lspconfig[name]
            config.capabilities = require("blink.cmp").get_lsp_capabilities()
            vim.lsp.config(lsp, config)
        end

        setup("lua-language-server", {
            settings = {
                Lua = {
                    diagnostics = {
                        globals = { "vim" },
                    },
                },
            },
        })

        vim.lsp.enable("lua_ls")

        vim.schedule(function()
            local buf = vim.api.nvim_get_current_buf()
            if vim.bo[buf].filetype == "lua" then
                for _, client in ipairs(vim.lsp.get_clients({ name = "lua_ls" })) do
                    if not vim.lsp.buf_is_attached(buf, client.id) then
                        vim.lsp.buf_attach_client(buf, client.id)
                    end
                end
            end
        end)

        vim.diagnostic.config({ virtual_text = true, update_in_insert = true })

        local virtual_text_enabled = true
        vim.keymap.set("n", "<leader>dv", function()
            virtual_text_enabled = not virtual_text_enabled
            vim.diagnostic.config({ virtual_text = virtual_text_enabled })
            print("Virtual text: " .. (virtual_text_enabled and "ON" or "OFF"))
        end, { desc = "Toggle diagnostic virtual text" })
    end,
}
