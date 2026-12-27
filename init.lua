vim.g.base46_cache = vim.fn.stdpath "data" .. "/base46/"
vim.g.mapleader = " "

-- bootstrap lazy and all plugins
local lazypath = vim.fn.stdpath "data" .. "/lazy/lazy.nvim"

if not vim.uv.fs_stat(lazypath) then
  local repo = "https://github.com/folke/lazy.nvim.git"
  vim.fn.system { "git", "clone", "--filter=blob:none", repo, "--branch=stable", lazypath }
end

vim.opt.rtp:prepend(lazypath)

local lazy_config = require "configs.lazy"

-- load plugins
require("lazy").setup({
  {
    "NvChad/NvChad",
    lazy = false,
    branch = "v2.5",
    import = "nvchad.plugins",
  },

  { import = "plugins" },
}, lazy_config)

-- load theme
dofile(vim.g.base46_cache .. "defaults")
dofile(vim.g.base46_cache .. "statusline")

require "options"
require "nvchad.autocmds"

require "mappings"
vim.schedule(function()
  require "mappings"
end)


vim.opt.relativenumber=true

-- set the tab spacing globally to 4 spaces
vim.opt.tabstop = 4       -- Number of visual spaces per TAB
vim.opt.shiftwidth = 4    -- Number of spaces used for each indentation level
vim.opt.expandtab = true  -- Use spaces instead of tabs
vim.opt.smartindent = true

-- for percentage of the file we've scrolled
-- Bubbles config for lualine
-- Author: lokesh-krishna
-- MIT license, see LICENSE for more details.

-- stylua: ignore
local colors = {
  blue   = '#80a0ff',
  cyan   = '#79dac8',
  black  = '#080808',
  white  = '#c6c6c6',
  red    = '#ff5189',
  violet = '#d183e8',
  grey   = '#303030',
}

local bubbles_theme = {
  normal = {
    a = { fg = colors.black, bg = colors.violet },
    b = { fg = colors.white, bg = colors.grey },
    c = { fg = colors.white },
  },

  insert = { a = { fg = colors.black, bg = colors.blue } },
  visual = { a = { fg = colors.black, bg = colors.cyan } },
  replace = { a = { fg = colors.black, bg = colors.red } },

  inactive = {
    a = { fg = colors.white, bg = colors.black },
    b = { fg = colors.white, bg = colors.black },
    c = { fg = colors.white },
  },
}

require('lualine').setup {
  options = {
    theme = bubbles_theme,
    component_separators = '',
    section_separators = { left = '', right = '' },
  },
  sections = {
    lualine_a = { { 'mode', separator = { left = '' }, right_padding = 2 } },
    lualine_b = { 'filename', 'branch' },
    lualine_c = {
      '%=', --[[ add your center components here in place of this comment ]]
    },
    lualine_x = {},
    lualine_y = { 'filetype', 'progress' },
    lualine_z = {
      { 'location', separator = { right = '' }, left_padding = 2 },
    },
  },
  inactive_sections = {
    lualine_a = { 'filename' },
    lualine_b = {},
    lualine_c = {},
    lualine_x = {},
    lualine_y = {},
    lualine_z = { 'location' },
  },
  tabline = {},
  extensions = {},
}




-- saving the visual blockwise selector (must be done before pasting
vim.keymap.set({'n'}, '<leader><C-v>', '<C-v>')
vim.keymap.set({'v'}, '<leader><C-v>', '<C-v>')
-- vim.keymap.set({'i'}, '<leader><C-v>', '<C-v>')

-- Copying to system clipboard
-- From current cursor position to EOL (normal mode)
vim.keymap.set({'n'}, '<C-c>', '"+y$')
vim.keymap.set({'v'}, '<C-c>', '"+y$')

-- Pasting to system clipboard
-- From current cursor position (normal mode)
vim.keymap.set({'n'}, '<C-v>', '"+p$')
vim.keymap.set({'v'}, '<C-v>', '"+p$')

-- Map CTLR-q and CTLR-e as moving to prev and next word respectively in every mode
-- From current cursor position to EOL (normal mode)
vim.keymap.set({'n','v','i'}, '<C-e>', '<S-right>')
vim.keymap.set({'n','v','i'}, '<C-q>', '<S-left>')

-- Map for the terminal for easier use
local t_opts = {silent = true}
--vim.keymap.set('t', '<C-x>', '<C-\\><C-N><C-w><esc>', t_opts) -- Get into interminal mode with 'x' (doesn't actually work)
-- Switch between windows easier
vim.keymap.set('t', '<C-h>', '<C-\\><C-N><C-w>h', t_opts) 
vim.keymap.set('t', '<C-j>', '<C-\\><C-N><C-w>j', t_opts)
vim.keymap.set('t', '<C-k>', '<C-\\><C-N><C-w>k', t_opts)
vim.keymap.set('t', '<C-l>', '<C-\\><C-N><C-w>l', t_opts)

-- Remaps CTLR-4 to $ in the 3 modes, for easier nave with other remappings
vim.keymap.set({ "n","i", "v" }, "<C-\\>", function()
  local mode = vim.api.nvim_get_mode().mode
  -- Go to normal mode and press $
  vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes("<Esc>$", true, false, true), "n", true)
  -- Return to original mode
  if mode == "i" then
    vim.api.nvim_feedkeys("a", "n", true)  -- back to insert
  elseif mode == "v" then
    vim.api.nvim_feedkeys("gv", "n", true)  -- reselect visual
  end
end, { noremap = true, silent = true })


-- Remove whitespace from LSP 
vim.lsp.handlers["textDocument/publishDiagnostics"] = function(_, result, ctx, config)
  if not result then return end

  -- Filter out whitespace-related diagnostics
  result.diagnostics = vim.tbl_filter(function(diagnostic)
    return not diagnostic.message:lower():match("trailing whitespace")
        and not diagnostic.message:lower():match("indentation")
        and not diagnostic.message:lower():match("whitespace")
  end, result.diagnostics)

  vim.lsp.diagnostic.on_publish_diagnostics(_, result, ctx, config)
end


-- 01/01/2026
-- Aim is to allow me to clear terminal with CTLR+SHIFT+l
-- this isn't the same as normal terminals as this will just do clear<enter>, so it won't clear the screen during an active process
vim.keymap.set('t', '<C-L>', function()
  -- vim.fn.feedkeys("clear", 't')
  local keys = vim.api.nvim_replace_termcodes("clear<CR>", true, false, true)
  vim.fn.feedkeys(keys, 't')
  
  local sb = vim.bo.scrollback
  vim.bo.scrollback = 1
  vim.bo.scrollback = sb
end, { desc = "Clear terminal screen and scrollback" })

-- 15/01/2026
-- enable ctrl+backspace to delete a word in insert mode. 
-- This is broken by default not sure why on Neovim.
-- Doesn't work for normal and visual mode since they register that as the terminal ^W input, and may
-- break it if changed
-- ctrl backspace is registered as the keybind of C-H

-- 05/12/2026 disable this because this leads to not being able to have <C-h> -> <Left> for movement
-- vim.keymap.set({'i'}, '<C-H>', '<C-w>')
vim.keymap.set({'i'}, '<C-H>', '<Left>')

-- 15/05/2026
-- use gt to enable tab change (`g <tab>`)
vim.keymap.set('n', 'gt', 'g<tab>')


require "plugins"


-- setting up tables rendering:
require('render-markdown').setup({
    pipe_table = {
        enabled = true,
        render_modes = false,
        cell = 'padded',
        cell_offset = function()
            return 0
        end,
        padding = 1,
        min_width = 0,
        border = {
            '┌', '┬', '┐',
            '├', '┼', '┤',
            '└', '┴', '┘',
            '│', '─',
        },
        border_enabled = true,
        border_virtual = false,
        alignment_indicator = '━',
        head = 'RenderMarkdownTableHead',
        row = 'RenderMarkdownTableRow',
        style = 'full',
        preset = 'heavy'
    },
    indent = {
        -- Mimic org-indent-mode behavior by indenting everything under a heading based on the
        -- level of the heading. Indenting starts from level 2 headings onward by default.
        -- Turn on / off org-indent-mode.
        enabled = false,
        -- Additional modes to render indents.
        render_modes = false,
        -- Amount of additional padding added for each heading level.
        per_level = 2,
        -- Heading levels <= this value will not be indented.
        -- Use 0 to begin indenting from the very first level.
        skip_level = 1,
        -- Do not indent heading titles, only the body.
        skip_heading = false,
        -- Prefix added when indenting, one per level.
        icon = '▎',
        -- Priority to assign to extmarks.
        priority = 0,
        -- Applied to icon.
        highlight = 'RenderMarkdownIndent',
    },
    heading = {
        -- Useful context to have when evaluating values.
        -- | level    | the number of '#' in the heading marker         |
        -- | sections | for each level how deeply nested the heading is |
        -- Turn on / off heading icon & background rendering.
        enabled = false,
    },
    bullet = {
        -- Turn on / off list bullet rendering
        enabled=false,
    }
})

-- 25/12/2026 Add this because Neovim v0.11.3 adds in autoread, this can lead to errors when programming in cpp after saving
vim.g.loaded_autoread = 1

-- 261227 update sessions to include tabs
vim.opt.sessionoptions = { "buffers", "curdir", "tabpages", "winsize", "help", "globals", "ski
prtp", "folds" }
