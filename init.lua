-- ========================================================================== --
--                               BASIC SETTINGS                               --
-- ========================================================================== --
vim.g.mapleader = " "         -- Set space as your leader key
vim.opt.number = true         -- Show line numbers
vim.opt.relativenumber = true -- Relative numbers for easier jumping
vim.opt.mouse = 'a'           -- Enable mouse support
vim.opt.termguicolors = true  -- Better colors
vim.opt.tabstop = 4           -- 4 spaces for tabs (standard for Rust/Zig)
vim.opt.shiftwidth = 4
vim.opt.expandtab = true

-- ========================================================================== --
--                           BOOTSTRAP PLUGIN MANAGER                         --
-- ========================================================================== --
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.loop.fs_stat(lazypath) then
  vim.fn.system({ "git", "clone", "--filter=blob:none", "https://github.com/folke/lazy.nvim.git", "--branch=stable", lazypath })
end
vim.opt.rtp:prepend(lazypath)

-- ========================================================================== --
--                                FORMAT CODE                                 --
-- ========================================================================== --
vim.keymap.set('n', '<leader>f', function() vim.lsp.buf.format() end, { desc = 'Format code' })

-- ========================================================================== --
--                               PLUGINS SETUP                                --
-- ========================================================================== --
require("lazy").setup({
    -- 1. Colorscheme (Dynamic Pywal)
    { 
        "AlphaTechnolog/pywal.nvim", 
        name = "pywal", 
        priority = 1000,
        config = function()
            vim.cmd("colorscheme pywal")
        
            -- Keep the background transparent for Kitty
            vim.api.nvim_set_hl(0, "Normal", { bg = "none" })
            vim.api.nvim_set_hl(0, "NormalFloat", { bg = "none" })
        
            -- Optional: Make Nvim-Tree transparent too
            vim.api.nvim_set_hl(0, "NvimTreeNormal", { bg = "none" })
        end
    },
    -- 2. File Explorer (Nvim-Tree)
    {
        "nvim-tree/nvim-tree.lua",
        dependencies = { "nvim-tree/nvim-web-devicons" },
        config = function()
            vim.g.loaded_netrw = 1
            vim.g.loaded_netrwPlugin = 1

            require("nvim-tree").setup({
                view = { width = 30 },
            })

            vim.keymap.set('n', '<leader>cd', '<cmd>NvimTreeToggle<CR>', { desc = "Toggle File Explorer" })
            vim.keymap.set('n', '<leader>cf', '<cmd>NvimTreeFocus<CR>', { desc = "Focus File Explorer" })
        end
    },

    -- 3. IDE-Style Terminal (ToggleTerm) + Floating btop HUD
    {
        "akinsho/toggleterm.nvim",
        version = "*",
        config = function()
            require("toggleterm").setup({
                size = 15,
                open_mapping = [[<C-\>]],
                direction = 'horizontal',
                shade_terminals = true,
                start_in_insert = true,
                insert_mappings = true,
            })

            local Terminal = require("toggleterm.terminal").Terminal
            local btop = Terminal:new({
                cmd = "btop",
                hidden = true,
                direction = "float",
                float_opts = {
                    border = "curved",
                    winblend = 10, -- Slight glass transparency
                },
            })

            vim.keymap.set("n", "<leader>bt", function() btop:toggle() end, { desc = "Toggle btop HUD" })
        end
    },

    -- 4. Syntax Highlighting
    { 
        "nvim-treesitter/nvim-treesitter", 
        build = ":TSUpdate",
        config = function()
            local status_ok, configs = pcall(require, "nvim-treesitter.configs")
            if not status_ok then return end

            configs.setup({
                ensure_installed = { "rust", "lua", "zig", "python", "markdown", "c", "html", "css", "javascript", "vim" },
                highlight = { enable = true },
            })
        end
    },

    -- 5. Search (Telescope)
    { 
        "nvim-telescope/telescope.nvim", 
        dependencies = { "nvim-lua/plenary.nvim" },
        keys = {
            { "<leader>ff", "<cmd>Telescope find_files<cr>", desc = "Find Files" },
            { "<leader>fg", "<cmd>Telescope live_grep<cr>", desc = "Search text" },
        }
    },

    -- 6. LSP & Completion Tools (Fixed for Neovim 0.11+)
    {
        "neovim/nvim-lspconfig",
        dependencies = {
            "williamboman/mason.nvim",
            "williamboman/mason-lspconfig.nvim",
        },
        config = function()
            require("mason").setup()
            
            -- Auto-install the Zig Language Server
            require("mason-lspconfig").setup({
                ensure_installed = { 
                    "zls",
                    "lua_ls",
                    "html",
                    "cssls",
                    "ts_ls",
                    "emmet_language_server",
                }, 
            })

            -- Enable servers natively (Neovim 0.11+) or via lspconfig fallback
            if vim.lsp.enable then
                vim.lsp.enable("zls")
                vim.lsp.enable("clangd")
                vim.lsp.enable("html")   -- Attach HTML server
                vim.lsp.enable("cssls")  -- Attach CSS server
                vim.lsp.enable("ts_ls")  -- Attach JS/TS server
                vim.lsp.enable("emmet_language_server") -- Attach Emmet natively
            else
                require("lspconfig").zls.setup({})
                require("lspconfig").clangd.setup({})
                require("lspconfig").html.setup({})   -- Attach HTML server
                require("lspconfig").cssls.setup({})  -- Attach CSS server
                require("lspconfig").ts_ls.setup({})  -- Attach JS/TS server
                require("lspconfig").emmet_language_server.setup({})
            end
        end
    },
    
    -- 7. Rust Power Tools
    { "mrcjkb/rustaceanvim", version = "^5", ft = { "rust" } },

    -- 8. Autocompletion Engine
    { 
        "hrsh7th/nvim-cmp", 
        dependencies = { "hrsh7th/cmp-nvim-lsp" },
        config = function()
            local cmp = require('cmp')
            cmp.setup({
                -- Add this snippet block:
                snippet = {
                    expand = function(args)
                        vim.snippet.expand(args.body) -- Uses Neovim's native snippet engine
                    end,
                },
                mapping = cmp.mapping.preset.insert({
                    ['<C-Space>'] = cmp.mapping.complete(),
                    
                    -- Pressing Enter on an Emmet suggestion will now expand it
                    ['<CR>'] = cmp.mapping.confirm({ select = true }), 
                    
                    -- Optional: Add Tab to confirm as well, since you specifically asked for it!
                    ['<Tab>'] = cmp.mapping.confirm({ select = true }),
                }),
                sources = cmp.config.sources({ { name = 'nvim_lsp' } })
            })
        end
    },

    -- 9. Live Server
    {
        "barrett-ruth/live-server.nvim",
        cmd = { "LiveServerStart", "LiveServerStop" },
        config = true
    },

    -- 10. Groq
    {
        "olimorris/codecompanion.nvim",
        dependencies = {
            "nvim-lua/plenary.nvim",
            "nvim-treesitter/nvim-treesitter",
        },
        config = function()
            require("codecompanion").setup({
                -- 'strategies' was renamed to 'interactions' in recent versions
                interactions = {
                    chat = { adapter = "custom_groq" },
                    inline = { adapter = "custom_groq" },
                },
                adapters = {
                    -- HTTP adapters MUST be nested inside the 'http' table now!
                    http = {
                        custom_groq = function()
                            -- Use the official openai_compatible template
                            return require("codecompanion.adapters").extend("openai_compatible", {
                                name = "custom_groq",
                                env = {
                                    url = "https://api.groq.com/openai",
                                    api_key = "GROQ_API_KEY", 
                                },
                                schema = {
                                    model = {
                                        default = "llama-3.3-70b-versatile",
                                    },
                                },
                            })
                        end,
                    },
                },
            })
        end,
    },

    -- 11. Markdown
    {
        "MeanderingProgrammer/render-markdown.nvim",
        dependencies = { 
            "nvim-treesitter/nvim-treesitter", 
            "nvim-tree/nvim-web-devicons" -- Or "nvim-mini/mini.icons"
        },
        -- The magic happens here: telling it to run in CodeCompanion buffers
        ft = { "markdown", "codecompanion" }, 
        opts = {
            -- Render the markdown in all modes (Normal, Insert, Visual)
            render_modes = true, 
            sign = { 
                -- Turns off the status column signs to keep the chat buffer clean
                enabled = false, 
            },
        },
    },

    -- 12. Discord Rich Presence
    --[[{
        "andweeb/presence.nvim",
        config = function()
            require("presence").setup({
                auto_update         = true,
                neovim_image_text   = "The One True Text Editor",
                main_image          = "neovim",
                editing_text        = "Editing %s",
                workspace_text      = "Working on %s",
            })
        end
    },]]

    -- 13. Floating HUD Command Line & Notifications (Noice)
    {
        "folke/noice.nvim",
        event = "VeryLazy",
        dependencies = {
            "MunifTanjim/nui.nvim",
            {
                "rcarriga/nvim-notify",
                opts = {
                    background_colour = "#000000", -- Prevents warnings with your transparent bg
                    render = "compact",
                    stages = "fade_in_slide_out",
                },
            },
        },
        opts = {
            lsp = {
                override = {
                    ["vim.lsp.util.convert_input_to_markdown_lines"] = true,
                    ["vim.lsp.util.stylize_markdown"] = true,
                    ["cmp.entry.get_documentation"] = true,
                },
            },
            presets = {
                bottom_search = false,       -- Keep search centered in the floating HUD
                command_palette = true,      -- Centered command box + popup menu
                long_message_to_split = true,
                lsp_doc_border = true,       -- Crisp borders on hover docs
            },
        },
    },

    -- 14. Animated Sci-Fi Cursor Trail
    {
        "sphamba/smear-cursor.nvim",
        opts = {
            stiffness = 0.8,
            trailing_stiffness = 0.5,
            distance_stop_animating = 0.5,
        },
    },

    -- 15. Cockpit Statusline (Matches your Pywal colors)
    {
        "nvim-lualine/lualine.nvim",
        dependencies = { "nvim-tree/nvim-web-devicons" },
        opts = {
            options = {
                theme = "pywal",
                component_separators = { left = '╲', right = '╱' },
                section_separators = { left = '', right = '' },
            },
            sections = {
                lualine_a = { 'mode' },
                lualine_b = { 'branch', 'diff', 'diagnostics' },
                lualine_c = { 'filename' },
                lualine_x = { 'filetype' },
                lualine_y = { 'progress' },
                lualine_z = { 'location' },
            },
        },
    },

    -- 16. Floating Keybind Deck (Which-Key)
    {
        "folke/which-key.nvim",
        event = "VeryLazy",
        opts = {
            preset = "helix", -- Compact floating HUD panel
        },
    },

    -- 17. Glowing Code Scope Guides
    {
        "lukas-reineke/indent-blankline.nvim",
        main = "ibl",
        opts = {
            indent = { char = "│" },
            scope = { enabled = true, show_start = true, show_end = false },
        },
    },
})

-- ========================================================================== --
--                                KEYBINDINGS                                 --
-- ========================================================================== --

-- Double-tap Escape to exit terminal typing mode (so you can scroll/copy)
vim.keymap.set('t', '<Esc><Esc>', '<C-\\><C-n>', { desc = "Exit terminal insert mode" })

-- Shortcut to run your Bevy/Rust game
vim.keymap.set("n", "<leader>rr", ":!cargo run<CR>", { desc = "Cargo Run" })

-- Toggle the AI chat window (works in both normal and visual mode)
vim.keymap.set({"n", "v"}, "<leader>cc", "<cmd>CodeCompanionChat Toggle<cr>", { desc = "Toggle AI Chat" })

-- Open the Actions menu (pre-built prompts like explain, fix, test)
vim.keymap.set({"n", "v"}, "<leader>ca", "<cmd>CodeCompanionActions<cr>", { desc = "AI Actions Menu" })

-- Run an inline AI prompt on highlighted code
vim.keymap.set("v", "<leader>ce", "<cmd>CodeCompanion<cr>", { desc = "AI Inline Edit" })

-- ========================================================================== --
--                                LSP SETTINGS                                --
-- ========================================================================== --

-- Generic LSP Keybinds (Works for Zig, Lua, etc.)
vim.api.nvim_create_autocmd('LspAttach', {
    callback = function(args)
        -- 'K' for hover documentation
        vim.keymap.set('n', 'K', vim.lsp.buf.hover, { buffer = args.buf, desc = "LSP Hover" })
        -- 'Space + a' for code actions (quick fixes)
        vim.keymap.set('n', '<leader>a', vim.lsp.buf.code_action, { buffer = args.buf, desc = "Code Action" })
    end,
})

-- Rustaceanvim specific overrides (Supercharges the generic ones above for Rust)
vim.g.rustaceanvim = {
    server = {
        on_attach = function(client, bufnr)
            vim.keymap.set("n", "K", function() vim.cmd.RustLsp('hover') end, { buffer = bufnr })
            vim.keymap.set("n", "<leader>a", function() vim.cmd.RustLsp('codeAction') end, { buffer = bufnr })
        end,
    },
}

-- Auto-reload Pywal theme whenever Wayle updates ~/.cache/wal
local wal_dir = vim.fn.expand("~/.cache/wal")
local watcher = (vim.uv or vim.loop).new_fs_event()
local debounce_timer = (vim.uv or vim.loop).new_timer()

local function reload_pywal()
    for name, _ in pairs(package.loaded) do
        if name:match("^pywal") then
            package.loaded[name] = nil
        end
    end

    vim.cmd("colorscheme pywal")
    vim.api.nvim_set_hl(0, "Normal", { bg = "none" })
    vim.api.nvim_set_hl(0, "NormalFloat", { bg = "none" })
    vim.api.nvim_set_hl(0, "NvimTreeNormal", { bg = "none" })

    local ok, lualine = pcall(require, "lualine")
    if ok then
        local cfg = lualine.get_config()
        cfg.options.theme = "pywal"
        lualine.setup(cfg)
    end
end

if watcher and vim.fn.isdirectory(wal_dir) == 1 then
    watcher:start(wal_dir, {}, function(err, filename)
        if err or not filename then return end
        -- Debounce 150ms so it only reloads once after Pywal finishes writing
        debounce_timer:stop()
        debounce_timer:start(150, 0, vim.schedule_wrap(reload_pywal))
    end)
end
