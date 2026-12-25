local nvlsp = require "nvchad.configs.lspconfig"
nvlsp.defaults()

-- NvChad applies its default mappings first; add ours when either server attaches.
vim.api.nvim_create_autocmd("LspAttach", {
  group = vim.api.nvim_create_augroup("UserLspMappings", { clear = true }),
  callback = function(args)
    local client = vim.lsp.get_client_by_id(args.data.client_id)
    if not client or (client.name ~= "clangd" and client.name ~= "pylsp") then
      return
    end

    local function map(lhs, rhs, desc)
      vim.keymap.set("n", lhs, rhs, { buffer = args.buf, desc = desc })
    end

    map("K", vim.lsp.buf.hover, "LSP hover")
    map("gd", vim.lsp.buf.definition, "Go to definition")
    map("gt", vim.lsp.buf.type_definition, "Go to type definition")
    map("gi", vim.lsp.buf.implementation, "Go to implementation")
    map("<leader>df", function()
      vim.diagnostic.jump { count = 1, float = true }
    end, "Go to next diagnostic")
    map("<leader>dp", function()
      vim.diagnostic.jump { count = -1, float = true }
    end, "Go to previous diagnostic")
    map("<leader>dl", function()
      require("telescope.builtin").diagnostics()
    end, "List workspace diagnostics")
    map("<leader>fr", function()
      require("telescope.builtin").lsp_references()
    end, "Find references")
  end,
})

vim.lsp.config("clangd", {
  -- Real project flags from compile_commands.json take precedence over this fallback.
  init_options = { fallbackFlags = { "-std=c++20" } },
})

vim.lsp.config("pylsp", {
  settings = { pylsp = { plugins = { jedi = vim.empty_dict() } } },
  before_init = function(_, config)
    local jedi = vim.tbl_get(config.settings or {}, "pylsp", "plugins", "jedi") or {}
    if jedi.environment then
      return
    end

    -- Prefer a project environment, then the environment used to launch Neovim.
    local environments = {}
    if config.root_dir then
      vim.list_extend(environments, { config.root_dir .. "/.venv", config.root_dir .. "/venv" })
    end
    for _, name in ipairs { "VIRTUAL_ENV", "CONDA_PREFIX" } do
      if vim.env[name] then
        table.insert(environments, vim.env[name])
      end
    end

    for _, environment in ipairs(environments) do
      if vim.fn.executable(environment .. "/bin/python") == 1 then
        jedi.environment = environment
        break
      end
    end
  end,
})

-- NvChad supplies shared capabilities, initialization, and lua_ls configuration.
vim.lsp.enable { "clangd", "pylsp" }
