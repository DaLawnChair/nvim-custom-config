
return {
    'meanderingprogrammer/render-markdown.nvim',
    dependencies = { 'nvim-treesitter/nvim-treesitter', 'echasnovski/mini.icons' },
    opts = {
        pipe_table = {
            enabled = true,
            style = 'full',      -- Renders a complete grid style border
            preset = 'round',    -- Options: 'none', 'round', 'double', 'heavy'
        },
    },
}
