-- Resources:
-- :Tutor
-- https://learnxinyminutes.com/docs/lua/
-- :help lua-guide or https://neovim.io/doc/user/lua-guide.html
-- :help or "<leader>sh"
-- :checkhealth

-- Set <space> as the leader key
-- See `:help mapleader`
--  NOTE: Set before plugins or wrong leader will be used
vim.g.mapleader = ' '
vim.g.maplocalleader = '\\'
vim.g.have_nerd_font = false -- No Nerd Font installed

-- [[ Setting options ]]
-- See `:help vim.o` and `:help option-list`

vim.o.number = true -- Make line numbers default
vim.o.relativenumber = true -- Relative numbering
vim.o.mouse = 'a' -- Enable mouse mode
vim.o.showmode = false -- Don't show the mode

-- Sync clipboard between OS and Neovim
-- Schedule the setting after `UiEnter` because it can increase startup-time
-- See `:help 'clipboard'`
vim.schedule(function() vim.o.clipboard = 'unnamedplus' end)

vim.o.breakindent = true -- Enable break indent
vim.o.linebreak = true -- Enable breaking by line
vim.o.undofile = true -- Save undo history even after opening/closing files

-- Case-insensitive searching UNLESS \C or
-- one or more capital letters in the search term
vim.o.ignorecase = true
vim.o.smartcase = true

vim.o.signcolumn = 'yes' -- Keep signcolumn on
vim.o.updatetime = 250 -- Decrease update time
vim.o.timeoutlen = 300 -- Decrease mapped sequence wait time

-- Configure how new splits should be opened
vim.o.splitright = true
vim.o.splitbelow = true

-- Set how neovim will display certain whitespace characters in the editor.
-- See `:help 'list'` and `:help 'listchars'`
--
-- Notice listchars is set using `vim.opt` instead of `vim.o`.
-- `vim.opt` offers an interface for conveniently interacting with tables.
-- See `:help lua-options` and `:help lua-guide-options`
vim.o.list = true
vim.opt.listchars = { tab = '» ', trail = '·', nbsp = '␣' }

-- Preview substitutions live as you type
vim.o.inccommand = 'split'

vim.o.cursorline = true -- Show which line your cursor is on
vim.o.scrolloff = 10 -- Number of lines to keep above and below cursor

-- If performing an operation that would fail due to unsaved changes in the buffer (like `:q`),
-- instead raise a dialog asking if you wish to save the current file(s)
-- See `:help 'confirm'`
vim.o.confirm = true

-- Enable auto-wrap text (t), auto-wrap comments (c), auto-insert comment leader (r),
-- format comments with gq (q), don't break long lines (l)
vim.o.formatoptions = 'croql'

-- Default indentation: 4 spaces
-- Filetype-specific overrides go in after/ftplugin/<filetype>.lua
vim.o.expandtab = true
vim.o.tabstop = 4
vim.o.shiftwidth = 4
vim.o.softtabstop = 4

-- Set fold
vim.o.foldcolumn = '0' -- Disable fold gutter
vim.o.foldlevel = 99
vim.o.foldlevelstart = 99
vim.o.foldenable = true

-- [[ Basic Keymaps ]]
-- See `:help vim.keymap.set()`

-- Better up and down
vim.keymap.set({ 'n', 'x' }, 'j', "v:count == 0 ? 'gj' : 'j'", { desc = 'Down', expr = true, silent = true })
vim.keymap.set({ 'n', 'x' }, '<Down>', "v:count == 0 ? 'gj' : 'j'", { desc = 'Down', expr = true, silent = true })
vim.keymap.set({ 'n', 'x' }, 'k', "v:count == 0 ? 'gk' : 'k'", { desc = 'Up', expr = true, silent = true })
vim.keymap.set({ 'n', 'x' }, '<Up>', "v:count == 0 ? 'gk' : 'k'", { desc = 'Up', expr = true, silent = true })

-- Resize window using <ctrl> arrow keys
vim.keymap.set('n', '<C-Up>', '<cmd>resize +2<cr>', { desc = 'Increase window height' })
vim.keymap.set('n', '<C-Down>', '<cmd>resize -2<cr>', { desc = 'Decrease window height' })
vim.keymap.set('n', '<C-Left>', '<cmd>vertical resize -2<cr>', { desc = 'Decrease window width' })
vim.keymap.set('n', '<C-Right>', '<cmd>vertical resize +2<cr>', { desc = 'Increase window width' })

-- Saner behavior of n and N
-- https://github.com/mhinz/vim-galore#saner-behavior-of-n-and-n
vim.keymap.set('n', 'n', "'Nn'[v:searchforward].'zv'", { expr = true, desc = 'Next search result' })
vim.keymap.set('x', 'n', "'Nn'[v:searchforward]", { expr = true, desc = 'Next search result' })
vim.keymap.set('o', 'n', "'Nn'[v:searchforward]", { expr = true, desc = 'Next search result' })
vim.keymap.set('n', 'N', "'nN'[v:searchforward].'zv'", { expr = true, desc = 'Prev search result' })
vim.keymap.set('x', 'N', "'nN'[v:searchforward]", { expr = true, desc = 'Prev search result' })
vim.keymap.set('o', 'N', "'nN'[v:searchforward]", { expr = true, desc = 'Prev search result' })

-- Better indenting
vim.keymap.set('x', '<', '<gv')
vim.keymap.set('x', '>', '>gv')

-- Commenting
vim.keymap.set('n', 'gco', 'o<esc>Vcx<esc><cmd>normal gcc<cr>fxa<bs>', { desc = 'Add comment below' })
vim.keymap.set('n', 'gcO', 'O<esc>Vcx<esc><cmd>normal gcc<cr>fxa<bs>', { desc = 'Add comment above' })

-- Misc
vim.keymap.set('n', 'U', '<C-R>', { desc = 'Redo last change' })
vim.keymap.set('n', '<leader>qq', '<cmd>qa<cr>', { desc = 'Quit All' })
vim.keymap.set('n', 'H', '<cmd>bprev<cr>', { desc = 'Previous buffer' })
vim.keymap.set('n', 'L', '<cmd>bnext<cr>', { desc = 'Next buffer' })

-- Delete current buffer and move to next hidden buffer
vim.keymap.set('n', '<leader>bd', function()
  local current = vim.api.nvim_get_current_buf()
  local bufs = vim.tbl_filter(function(b) return vim.fn.buflisted(b) == 1 end, vim.api.nvim_list_bufs())

  if #bufs <= 1 then
    vim.cmd 'bd'
    return
  end

  local next_buf = bufs[1]
  for i, b in ipairs(bufs) do
    if b == current then
      next_buf = bufs[(i % #bufs) + 1]
      break
    end
  end

  vim.api.nvim_set_current_buf(next_buf)
  vim.cmd('bd ' .. current)
end, { desc = 'Delete buffer' })

-- Delete all hidden (not visible in any window) buffers
vim.keymap.set('n', '<leader>bD', function()
  local visible = {}
  for _, win in ipairs(vim.api.nvim_list_wins()) do
    visible[vim.api.nvim_win_get_buf(win)] = true
  end
  local count = 0
  for _, buf in ipairs(vim.api.nvim_list_bufs()) do
    if vim.api.nvim_buf_is_loaded(buf) and not visible[buf] then
      vim.api.nvim_buf_delete(buf, {})
      count = count + 1
    end
  end
  vim.notify('Deleted ' .. count .. ' hidden buffer(s)')
end, { desc = 'Delete hidden buffers' })

-- Clear highlights on search when pressing <Esc> in normal mode
-- See `:help hlsearch`
vim.keymap.set('n', '<Esc>', '<cmd>nohlsearch<CR>')

-- Diagnostic Config & Keymaps
-- See :help vim.diagnostic.Opts
vim.diagnostic.config {
  update_in_insert = false,
  severity_sort = true,
  float = { border = 'rounded', source = 'if_many' },
  underline = { severity = { min = vim.diagnostic.severity.WARN } },

  virtual_text = true, -- Text shows up at the end of the line
  virtual_lines = false, -- Text shows up underneath the line, with virtual lines

  -- Auto open the float, so you can easily read the errors when jumping with `[d` and `]d`
  jump = { float = true },
}

vim.keymap.set('n', '<leader>q', vim.diagnostic.setloclist, { desc = 'Quickfix list' })
vim.keymap.set('n', '<leader>cd', vim.diagnostic.open_float, { desc = 'Line diagnostics' })

-- Don't write LSP trace/error logs to ~/.local/state/nvim/lsp.log
vim.lsp.set_log_level 'off'

-- Keybinds to make split navigation easier.
-- See `:help wincmd` for a list of all window commands

-- Use CTRL+<hjkl> to switch between windows
-- See smart-splits.nvim, which integrates with Wezterm panes

-- Split panes
vim.keymap.set('n', '<leader>|', '<C-w>v', { desc = 'Split left pane' })
vim.keymap.set('n', '<leader>_', '<C-w>s', { desc = 'Split bottom pane' })

-- [[ Basic Autocommands ]]
-- See `:help lua-guide-autocommands`

-- Highlight when yanking (copying) text
-- See `:help vim.hl.on_yank()`
vim.api.nvim_create_autocmd('TextYankPost', {
  desc = 'Highlight when yanking (copying) text',
  group = vim.api.nvim_create_augroup('kickstart-highlight-yank', { clear = true }),
  callback = function() vim.hl.on_yank() end,
})

-- [[ Install `lazy.nvim` plugin manager ]]
-- See `:help lazy.nvim.txt` or https://github.com/folke/lazy.nvim for more info
local lazypath = vim.fn.stdpath 'data' .. '/lazy/lazy.nvim'
if not (vim.uv or vim.loop).fs_stat(lazypath) then
  local lazyrepo = 'https://github.com/folke/lazy.nvim.git'
  local out = vim.fn.system { 'git', 'clone', '--filter=blob:none', '--branch=stable', lazyrepo, lazypath }
  if vim.v.shell_error ~= 0 then error('Error cloning lazy.nvim:\n' .. out) end
end

---@type vim.Option
local rtp = vim.opt.rtp
rtp:prepend(lazypath)

-- [[ Configure and install plugins ]]
-- To check the current status of plugins, run :Lazy
-- To update plugins, run :Lazy update
-- You can press `?` in this menu for help

-- Plugins can be added via a link or github org/name.
-- To run setup automatically, use `opts = {}`
-- Alternatively, use `config = function() require('plugin').setup() end` for full control over the configuration.

-- Plugins can also be configured to run Lua code when they are loaded
-- This is often very useful to both group configuration, as well as handle
-- lazy loading plugins that don't need to be loaded immediately at startup.
-- For example, in which-key, event = 'VimEnter' loads the plugin before all the UI elements are loaded
-- Events can be normal autocommands events (`:help autocmd-events`)
-- Then, because we use the `opts` key (recommended), the configuration runs
-- after the plugin has been loaded as `require(MODULE).setup(opts)`

-- Plugins can also specify dependencies
-- The dependencies are proper plugin specifications as well - anything
-- you do for a plugin at the top level, you can do for a dependency.
-- Use the `dependencies` key to specify the dependencies of a particular plugin

require('lazy').setup({
  { -- Show pending keybinds
    'folke/which-key.nvim',
    event = 'VimEnter',
    ---@module 'which-key'
    ---@type wk.Opts
    ---@diagnostic disable-next-line: missing-fields
    opts = {
      delay = 500, -- Delay between pressing a key and opening which-key (ms)
      icons = { mappings = vim.g.have_nerd_font },
      spec = {
        { '<leader>s', group = '[S]earch', mode = { 'n', 'v' } },
        { '<leader>c', group = '[C]ode', mode = { 'n', 'v' } },
        { '<leader>g', group = '[G]it', mode = { 'n', 'v' } },
        { '<leader>gh', group = '[H]unk', mode = { 'n', 'v' } },
        { '<leader>u', group = '[U]I', mode = { 'n', 'v' } },
        { '<leader>m', group = '[M]arkdown', mode = { 'n' } },
        { '<leader>q', hidden = true },
      },
      plugins = {
        marks = true,
      },
      preset = 'helix', -- Show to the side
    },
  },

  { -- Fuzzy finder (files, lsp, etc)
    -- The easiest way to use Telescope, is to start by doing something like :Telescope help_tags
    'nvim-telescope/telescope.nvim',
    enabled = true,
    event = 'VimEnter',
    dependencies = {
      'nvim-lua/plenary.nvim',
      {
        'nvim-telescope/telescope-fzf-native.nvim',
        build = 'make',
        -- Determine whether plugin should be installed and loaded
        cond = function() return vim.fn.executable 'make' == 1 end,
      },
      { 'nvim-telescope/telescope-ui-select.nvim' },
    },
    config = function()
      -- [[ Configure Telescope ]]
      -- See `:help telescope` and `:help telescope.setup()`
      require('telescope').setup {
        extensions = {
          ['ui-select'] = { require('telescope.themes').get_dropdown() },
        },
      }

      -- Enable Telescope extensions if they are installed
      pcall(require('telescope').load_extension, 'fzf')
      pcall(require('telescope').load_extension, 'ui-select')

      -- See `:help telescope.builtin`
      local builtin = require 'telescope.builtin'
      vim.keymap.set('n', '<leader>sh', builtin.help_tags, { desc = 'Search help' })
      vim.keymap.set('n', '<leader>sk', builtin.keymaps, { desc = 'Search keymaps' })
      vim.keymap.set('n', '<leader><leader>', builtin.find_files, { desc = 'Search files' })
      vim.keymap.set('n', '<leader>ss', builtin.builtin, { desc = 'Search select telescope' })
      vim.keymap.set({ 'n', 'v' }, '<leader>sw', builtin.grep_string, { desc = 'Search current word' })
      vim.keymap.set('n', '<leader>sg', builtin.live_grep, { desc = 'Search grep' })
      vim.keymap.set('n', '<leader>sd', builtin.diagnostics, { desc = 'Search diagnostics' })
      vim.keymap.set('n', '<leader>sc', builtin.commands, { desc = 'Search commands' })
      vim.keymap.set('n', '<leader>sb', builtin.buffers, { desc = 'Search buffers' })

      -- This runs on LSP attach per buffer
      -- (see main LSP attach function in 'neovim/nvim-lspconfig' config for more info
      -- This allows easily switching between pickers
      vim.api.nvim_create_autocmd('LspAttach', {
        group = vim.api.nvim_create_augroup('telescope-lsp-attach', { clear = true }),
        callback = function(event)
          local buf = event.buf
          -- Find references for the word under your cursor.
          vim.keymap.set('n', 'gr', builtin.lsp_references, { buffer = buf, desc = 'Goto references' })
          -- Jump to the implementation of the word under your cursor
          vim.keymap.set('n', 'gI', builtin.lsp_implementations, { buffer = buf, desc = 'Goto implementation' })
          -- Jump to the definition of the word under your cursor
          vim.keymap.set('n', 'gd', builtin.lsp_definitions, { buffer = buf, desc = 'Goto definition' })
          -- Fuzzy find all the symbols in your current document
          vim.keymap.set('n', 'gO', builtin.lsp_document_symbols, { buffer = buf, desc = 'Open document symbols' })
          -- Fuzzy find all the symbols in your current workspace
          vim.keymap.set('n', 'gW', builtin.lsp_dynamic_workspace_symbols, { buffer = buf, desc = 'Open workspace symbols' })
          -- Jump to the type of the word under your cursor
          vim.keymap.set('n', 'gt', builtin.lsp_type_definitions, { buffer = buf, desc = 'Goto type definition' })
        end,
      })

      -- Override default behavior and theme when searching
      vim.keymap.set(
        'n',
        '<leader>/',
        function()
          builtin.current_buffer_fuzzy_find(require('telescope.themes').get_dropdown {
            winblend = 10,
            previewer = false,
          })
        end,
        { desc = '[/] Fuzzily search in current buffer' }
      )

      -- It's also possible to pass additional configuration options.
      --  See `:help telescope.builtin.live_grep()` for information about particular keys
      vim.keymap.set(
        'n',
        '<leader>s/',
        function()
          builtin.live_grep {
            grep_open_files = true,
            prompt_title = 'Live Grep in Open Files',
          }
        end,
        { desc = 'Search [/] in open files' }
      )

      -- Shortcut for searching your Neovim configuration files
      vim.keymap.set('n', '<leader>sn', function() builtin.find_files { cwd = vim.fn.stdpath 'config' } end, { desc = 'Search Neovim files' })
    end,
  },

  { -- LSP
    'neovim/nvim-lspconfig',
    dependencies = {
      -- Automatically install LSPs and related tools to stdpath for Neovim
      -- Mason must be loaded before its dependents so we need to set it up here.
      {
        'mason-org/mason.nvim',
        ---@module 'mason.settings'
        ---@type MasonSettings
        ---@diagnostic disable-next-line: missing-fields
        opts = {},
      },
      -- Maps LSP server names between nvim-lspconfig and Mason package names.
      'mason-org/mason-lspconfig.nvim',
      'WhoIsSethDaniel/mason-tool-installer.nvim',

      -- Useful status updates for LSP.
      { 'j-hui/fidget.nvim', opts = {} },
    },
    ---@type table<string, vim.lsp.Config>
    opts = {
      servers = {
        clangd = {},
        gopls = {},
        pyright = {},
        rust_analyzer = {},
        ts_ls = {},
        mdx_analyzer = {},

        -- Special Lua Config, as recommended by neovim help docs
        lua_ls = {
          on_init = function(client)
            if client.workspace_folders then
              local path = client.workspace_folders[1].name
              if path ~= vim.fn.stdpath 'config' and (vim.uv.fs_stat(path .. '/.luarc.json') or vim.uv.fs_stat(path .. '/.luarc.jsonc')) then return end
            end

            client.config.settings.Lua = vim.tbl_deep_extend('force', client.config.settings.Lua, {
              runtime = {
                version = 'LuaJIT',
                path = { 'lua/?.lua', 'lua/?/init.lua' },
              },
              workspace = {
                checkThirdParty = false,
                -- NOTE: this is a lot slower and will cause issues when working on your own configuration.
                --  See https://github.com/neovim/nvim-lspconfig/issues/3189
                library = vim.tbl_extend('force', vim.api.nvim_get_runtime_file('', true), {
                  '${3rd}/luv/library',
                  '${3rd}/busted/library',
                }),
              },
            })
          end,
          settings = {
            Lua = {},
          },
        },
      },
    },

    config = function(_, opts)
      --  This function gets run when an LSP attaches to a particular buffer
      vim.api.nvim_create_autocmd('LspAttach', {
        group = vim.api.nvim_create_augroup('kickstart-lsp-attach', { clear = true }),
        callback = function(event)
          vim.keymap.set({ 'n' }, '<leader>cr', vim.lsp.buf.rename, { buffer = event.buf, desc = 'Rename variable' })
          vim.keymap.set({ 'n', 'x' }, '<leader>ca', vim.lsp.buf.code_action, { buffer = event.buf, desc = 'Code action' })
          vim.keymap.set({ 'n' }, 'gD', vim.lsp.buf.declaration, { buffer = event.buf, desc = 'Goto declaration' })

          -- The following two autocommands are used to highlight references of the
          -- word under your cursor when your cursor rests there for a little while.
          -- See `:help CursorHold` for information about when this is executed
          --
          -- When you move your cursor, the highlights will be cleared (the second autocommand).
          local client = vim.lsp.get_client_by_id(event.data.client_id)
          if client and client:supports_method('textDocument/documentHighlight', event.buf) then
            local highlight_augroup = vim.api.nvim_create_augroup('kickstart-lsp-highlight', { clear = false })
            vim.api.nvim_create_autocmd({ 'CursorHold', 'CursorHoldI' }, {
              buffer = event.buf,
              group = highlight_augroup,
              callback = vim.lsp.buf.document_highlight,
            })

            vim.api.nvim_create_autocmd({ 'CursorMoved', 'CursorMovedI' }, {
              buffer = event.buf,
              group = highlight_augroup,
              callback = vim.lsp.buf.clear_references,
            })

            vim.api.nvim_create_autocmd('LspDetach', {
              group = vim.api.nvim_create_augroup('kickstart-lsp-detach', { clear = true }),
              callback = function(event2)
                vim.lsp.buf.clear_references()
                vim.api.nvim_clear_autocmds { group = 'kickstart-lsp-highlight', buffer = event2.buf }
              end,
            })
          end
        end,
      })

      -- Ensure the servers and tools above are installed
      -- To check the current status of installed tools and/or manually install other tools, you can run :Mason
      local ensure_installed = vim.tbl_keys(opts.servers or {})
      vim.list_extend(ensure_installed, { 'isort', 'ruff', 'stylua' })
      require('mason-tool-installer').setup { ensure_installed = ensure_installed }

      for name, server in pairs(opts.servers or {}) do
        vim.lsp.config(name, server)
        if name ~= '*' then vim.lsp.enable(name) end
      end
    end,
  },

  { -- Autoformat
    'stevearc/conform.nvim',
    event = { 'BufWritePre' },
    cmd = { 'ConformInfo' },
    keys = {
      {
        '<leader>cf',
        function() require('conform').format { async = true, lsp_format = 'fallback' } end,
        mode = '',
        desc = 'Format buffer',
      },
      {
        '<leader>f',
        function() require('conform').format { async = true, lsp_format = 'fallback' } end,
        mode = '',
        desc = 'Format buffer',
      },
    },
    ---@module 'conform'
    ---@type conform.setupOpts
    opts = {
      notify_on_error = true,
      format_on_save = function(bufnr)
        if vim.g.autoformat == false then return nil end
        -- Disable "format_on_save lsp_fallback" for languages that don't
        -- have a well standardized coding style. You can add additional
        -- languages here or re-enable it for the disabled ones.
        local disable_filetypes = {} -- c = true
        if disable_filetypes[vim.bo[bufnr].filetype] then
          return nil
        else
          return {
            timeout_ms = 500,
            lsp_format = 'fallback',
          }
        end
      end,
      formatters_by_ft = {
        lua = { 'stylua' },
        python = { 'isort', 'ruff' },
        typescript = { 'prettier' },
        typescriptreact = { 'prettier' },
        css = { 'prettier' },
        html = { 'prettier' },
        json = { 'prettier' },
        yaml = { 'prettier' },
      },
    },
  },

  { -- Autocompletion
    'saghen/blink.cmp',
    event = 'VimEnter',
    version = '1.*',
    dependencies = {
      -- Snippet Engine
      {
        'L3MON4D3/LuaSnip',
        version = '2.*',
        build = (function()
          -- Build Step is needed for regex support in snippets.
          -- This step is not supported in many windows environments.
          -- Remove the below condition to re-enable on windows.
          if vim.fn.has 'win32' == 1 or vim.fn.executable 'make' == 0 then return end
          return 'make install_jsregexp'
        end)(),
        dependencies = {
          -- `friendly-snippets` contains a variety of premade snippets.
          --  See https://github.com/rafamadriz/friendly-snippets
          {
            'rafamadriz/friendly-snippets',
            config = function() require('luasnip.loaders.from_vscode').lazy_load() end,
          },
        },
        opts = {},
      },
    },
    ---@module 'blink.cmp'
    ---@type blink.cmp.Config
    opts = {
      keymap = {
        -- 'default' (recommended) for mappings similar to built-in completions
        --   <c-y> to accept ([y]es) the completion.
        --    This will auto-import if your LSP supports it.
        --    This will expand snippets if the LSP sent a snippet.
        -- 'super-tab' for tab to accept
        -- 'enter' for enter to accept
        -- 'none' for no mappings
        --
        -- For an understanding of why the 'default' preset is recommended,
        -- you will need to read `:help ins-completion`
        --
        -- No, but seriously. Please read `:help ins-completion`, it is really good!
        --
        -- All presets have the following mappings:
        -- <tab>/<s-tab>: move to right/left of your snippet expansion
        -- <c-space>: Open menu or open docs if already open
        -- <c-n>/<c-p> or <up>/<down>: Select next/previous item
        -- <c-e>: Hide menu
        -- <c-k>: Toggle signature help
        --
        -- See :h blink-cmp-config-keymap for defining your own keymap
        preset = 'super-tab',

        -- For more advanced Luasnip keymaps (e.g. selecting choice nodes, expansion) see:
        --    https://github.com/L3MON4D3/LuaSnip?tab=readme-ov-file#keymaps
      },

      appearance = {
        -- 'mono' (default) for 'Nerd Font Mono' or 'normal' for 'Nerd Font'
        -- Adjusts spacing to ensure icons are aligned
        nerd_font_variant = 'mono',
      },

      completion = {
        -- By default, you may press `<c-space>` to show the documentation.
        -- Optionally, set `auto_show = true` to show the documentation after a delay.
        documentation = { auto_show = false, auto_show_delay_ms = 500 },

        -- Keep preselect (first item highlighted) but don't insert it into the
        -- buffer just from moving the selection with <C-n>/<C-p>/<Up>/<Down>.
        list = { selection = { preselect = true, auto_insert = false } },
      },

      sources = {
        default = { 'lsp', 'path', 'snippets', 'buffer' },
      },

      snippets = { preset = 'luasnip' },

      -- Blink.cmp includes an optional, recommended rust fuzzy matcher,
      -- which automatically downloads a prebuilt binary when enabled.
      --
      -- By default, we use the Lua implementation instead, but you may enable
      -- the rust implementation via `'prefer_rust_with_warning'`
      --
      -- See :h blink-cmp-config-fuzzy for more information
      fuzzy = { implementation = 'lua' },

      -- Shows a signature help window while you type arguments for a function
      signature = { enabled = true },
    },
  },

  { -- Color scheme
    -- To see what colorschemes are already installed, run `:Telescope colorscheme`
    'loctvl842/monokai-pro.nvim',
    lazy = false,
    priority = 1000, -- Make sure to load this before all the other start plugins.
    config = function()
      require('monokai-pro').setup()
      vim.cmd.colorscheme 'monokai-pro'

      -- The theme's default completion-menu colors are low contrast: the
      -- selected row is gray-on-gray, and unselected rows (#939293 on
      -- #403E41) sit below the WCAG AA minimum contrast ratio.
      --
      -- Selection is implemented via the native `cursorline` (see blink.cmp's
      -- winhighlight: CursorLine:BlinkCmpMenuSelection). Setting `fg` there
      -- overrides the foreground for the *entire* line, including the kind
      -- icon, regardless of highlight priority -- that's a cursorline quirk,
      -- not something blink.cmp's priority config can fix. So the selection
      -- highlight only sets `bg`, and the label text gets its own explicit
      -- white `fg` directly (applies whether selected or not), leaving the
      -- kind-icon highlight groups (colored per item type) untouched.
      vim.api.nvim_set_hl(0, 'BlinkCmpMenuSelection', { bg = '#6E6C6F' })
      vim.api.nvim_set_hl(0, 'PmenuSel', { bg = '#6E6C6F' })
      vim.api.nvim_set_hl(0, 'Pmenu', { bg = '#403E41', fg = '#FCFCFA' })
      vim.api.nvim_set_hl(0, 'BlinkCmpLabel', { fg = '#FCFCFA' })
    end,
  },

  { -- Highlight todo, notes, etc in comments
    'folke/todo-comments.nvim',
    event = 'VimEnter',
    dependencies = { 'nvim-lua/plenary.nvim' },
    ---@module 'todo-comments'
    ---@type TodoOptions
    ---@diagnostic disable-next-line: missing-fields
    opts = { signs = false },
  },

  { -- Collection of various small independent plugins/modules
    --  See: https://github.com/nvim-mini/mini.nvim
    'nvim-mini/mini.nvim',
    config = function()
      -- Better Around/Inside textobjects
      --
      -- Examples:
      --  - va)  - [V]isually select [A]round [)]paren
      --  - yinq - [Y]ank [I]nside [N]ext [Q]uote
      --  - ci'  - [C]hange [I]nside [']quote
      require('mini.ai').setup { n_lines = 500 }

      -- Add/delete/replace surroundings (brackets, quotes, etc.)
      --
      -- - saiw) - [S]urround [A]dd [I]nner [W]ord [)]Paren
      -- - sd'   - [S]urround [D]elete [']quotes
      -- - sr)'  - [S]urround [R]eplace [)] [']
      require('mini.surround').setup()

      -- Tabline
      require('mini.tabline').setup {
        show_icons = false,
      }

      -- Statusline
      local statusline = require 'mini.statusline'
      statusline.setup {
        use_icons = vim.g.have_nerd_font,
        content = {
          active = function()
            local filepath = vim.fn.expand '%:p'
            local size_bytes = vim.fn.getfsize(vim.fn.expand '%')
            local size_str
            if size_bytes < 0 then
              size_str = ''
            elseif size_bytes < 1024 then
              size_str = size_bytes .. 'B'
            elseif size_bytes < 1024 * 1024 then
              size_str = string.format('%.1fK', size_bytes / 1024)
            else
              size_str = string.format('%.1fM', size_bytes / (1024 * 1024))
            end
            local available = vim.api.nvim_win_get_width(0) - #size_str
            if #filepath > available then filepath = '<' .. filepath:sub(-(available - 1)) end
            return filepath .. '%=' .. size_str
          end,
          inactive = function()
            local filepath = vim.fn.expand '%:p'
            local available = vim.api.nvim_win_get_width(0)
            if #filepath > available then filepath = '<' .. filepath:sub(-(available - 1)) end
            return filepath
          end,
        },
      }
    end,
  },

  { -- Highlight, edit, and navigate code
    'nvim-treesitter/nvim-treesitter',
    lazy = false,
    build = ':TSUpdate',
    branch = 'main',
    -- [[ Configure Treesitter ]]
    -- See `:help nvim-treesitter-intro`
    config = function()
      local parsers = { 'bash', 'c', 'diff', 'html', 'lua', 'luadoc', 'markdown', 'markdown_inline', 'query', 'rust', 'vim', 'vimdoc' }
      require('nvim-treesitter').install(parsers)
      vim.api.nvim_create_autocmd('FileType', {
        callback = function(args)
          local buf, filetype = args.buf, args.match

          local language = vim.treesitter.language.get_lang(filetype)
          if not language then return end

          -- Check if parser exists and load it
          if not vim.treesitter.language.add(language) then return end
          -- Enables syntax highlighting and other treesitter features
          vim.treesitter.start(buf, language)

          -- Enables treesitter based folds
          -- for more info on folds see `:help folds`
          -- Skip when the window is in diff mode (e.g. Diffview) so we don't
          -- override its foldmethod=diff and cause redraw glitches
          if not vim.wo.diff then
            vim.wo.foldexpr = 'v:lua.vim.treesitter.foldexpr()'
            vim.wo.foldmethod = 'expr'
            vim.wo.foldlevel = 99
          end

          -- Enables treesitter based indentation
          vim.bo.indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
        end,
      })
    end,
  },

  -- Editor

  { -- File tree
    'nvim-neo-tree/neo-tree.nvim',
    cmd = 'Neotree',
    dependencies = {
      'nvim-lua/plenary.nvim',
      'MunifTanjim/nui.nvim',
    },
    keys = {
      {
        '<leader>ue',
        function() require('neo-tree.command').execute { toggle = true, dir = vim.uv.cwd() } end,
        desc = 'File explorer',
      },
      {
        '<leader>ug',
        function() require('neo-tree.command').execute { source = 'git_status', toggle = true } end,
        desc = 'Git explorer',
      },
      {
        '<leader>ub',
        function() require('neo-tree.command').execute { source = 'buffers', toggle = true } end,
        desc = 'Buffer explorer',
      },
    },
    deactivate = function() vim.cmd [[Neotree close]] end,
    init = function()
      -- FIX: use `autocmd` for lazy-loading neo-tree instead of directly requiring it,
      -- because `cwd` is not set up properly.
      vim.api.nvim_create_autocmd('BufEnter', {
        group = vim.api.nvim_create_augroup('Neotree_start_directory', { clear = true }),
        desc = 'Start Neo-tree with directory',
        once = true,
        callback = function()
          if package.loaded['neo-tree'] then
            return
          else
            local stats = vim.uv.fs_stat(vim.fn.argv(0))
            if stats and stats.type == 'directory' then require 'neo-tree' end
          end
        end,
      })
    end,
    opts = {
      sources = { 'filesystem', 'buffers', 'git_status' },
      open_files_do_not_replace_types = { 'terminal', 'Trouble', 'trouble', 'qf', 'Outline' },
      filesystem = {
        bind_to_cwd = false,
        follow_current_file = { enabled = true },
        use_libuv_file_watcher = true,
      },
      window = {
        mappings = {
          ['<space>'] = 'none',
          ['Y'] = {
            function(state)
              local node = state.tree:get_node()
              local path = node:get_id()
              vim.fn.setreg('+', path, 'c')
            end,
            desc = 'Copy Path to Clipboard',
          },
          ['O'] = {
            function(state) require('lazy.util').open(state.tree:get_node().path, { system = true }) end,
            desc = 'Open with System Application',
          },
          ['P'] = { 'toggle_preview', config = { use_float = false } },
        },
      },
      default_component_configs = {
        indent = {
          -- if nil and file nesting is enabled, will enable expanders
          with_expanders = true,
          expander_collapsed = '',
          expander_expanded = '',
          expander_highlight = 'NeoTreeExpander',
        },
        git_status = {
          symbols = {
            unstaged = 'U',
            staged = 'S',
          },
        },
      },
    },
    config = function(_, opts)
      local function on_move(data) Snacks.rename.on_rename_file(data.source, data.destination) end

      local events = require 'neo-tree.events'
      opts.event_handlers = opts.event_handlers or {}
      vim.list_extend(opts.event_handlers, {
        { event = events.FILE_MOVED, handler = on_move },
        { event = events.FILE_RENAMED, handler = on_move },
      })
      require('neo-tree').setup(opts)
      vim.api.nvim_create_autocmd('TermClose', {
        pattern = '*lazygit',
        callback = function()
          if package.loaded['neo-tree.sources.git_status'] then require('neo-tree.sources.git_status').refresh() end
        end,
      })
    end,
  },

  { -- Multicursor
    'jake-stewart/multicursor.nvim',
    branch = '1.0',
    config = function()
      local mc = require 'multicursor-nvim'
      mc.setup()

      -- Add a new cursor by matching word/selection
      vim.keymap.set({ 'n', 'x' }, '<leader>n', function() mc.matchAddCursor(1) end, { desc = 'Add cursor' })
      vim.keymap.set({ 'n', 'x' }, '<leader>N', function() mc.matchAddCursor(-1) end, { desc = 'Add cursor before' })

      -- Add a cursor for all matches of cursor word/selection in the document.
      vim.keymap.set({ 'n', 'x' }, '<leader>A', mc.matchAllAddCursors, { desc = 'Add cursor for all matches' })

      -- Append/insert for each line of visual selections
      vim.keymap.set('x', 'I', mc.insertVisual, { desc = 'Insert cursor' })
      vim.keymap.set('x', 'A', mc.appendVisual, { desc = 'Append cursor' })

      -- Add and remove cursors with control + left click.
      vim.keymap.set('n', '<c-leftmouse>', mc.handleMouse)
      vim.keymap.set('n', '<c-leftdrag>', mc.handleMouseDrag)
      vim.keymap.set('n', '<c-leftrelease>', mc.handleMouseRelease)

      -- Disable and enable cursors.
      vim.keymap.set({ 'n', 'x' }, '<c-q>', mc.toggleCursor)

      -- Disable autotag's > keymap when entering insert mode with multiple cursors,
      -- then restore it on leave. Autotag uses a buffer-local keymap that conflicts
      -- with multicursor's cursor replication.
      local _autotag_detached = {}
      vim.api.nvim_create_autocmd('InsertEnter', {
        callback = function()
          if mc.hasCursors() then
            local bufnr = vim.api.nvim_get_current_buf()
            require('nvim-ts-autotag.internal').detach(bufnr)
            _autotag_detached[bufnr] = true
          end
        end,
      })
      vim.api.nvim_create_autocmd('InsertLeave', {
        callback = function()
          local bufnr = vim.api.nvim_get_current_buf()
          if _autotag_detached[bufnr] then
            _autotag_detached[bufnr] = nil
            local autotag = require 'nvim-ts-autotag.internal'
            autotag.detach(bufnr) -- reset buffer_tag so attach proceeds
            autotag.attach(bufnr)
          end
        end,
      })

      -- Mappings defined in a keymap layer only apply when there are
      -- multiple cursors. This lets you have overlapping mappings.
      mc.addKeymapLayer(function(layerSet)
        -- Select a different cursor as the main one.
        layerSet({ 'n', 'x' }, '<left>', mc.prevCursor)
        layerSet({ 'n', 'x' }, '<right>', mc.nextCursor)

        -- Delete the main cursor.
        layerSet({ 'n', 'x' }, '<leader>x', mc.deleteCursor)

        -- Enable and clear cursors using escape.
        layerSet('n', '<esc>', function()
          if not mc.cursorsEnabled() then
            mc.enableCursors()
          else
            mc.clearCursors()
          end
        end)
      end)

      -- Customize how cursors look.
      local hl = vim.api.nvim_set_hl
      hl(0, 'MultiCursorCursor', { link = 'Cursor' })
      hl(0, 'MultiCursorVisual', { link = 'Visual' })
      hl(0, 'MultiCursorSign', { link = 'SignColumn' })
      hl(0, 'MultiCursorMatchPreview', { link = 'Search' })
      hl(0, 'MultiCursorDisabledCursor', { link = 'Visual' })
      hl(0, 'MultiCursorDisabledVisual', { link = 'Visual' })
      hl(0, 'MultiCursorDisabledSign', { link = 'SignColumn' })
    end,
  },

  { -- Search and replace
    'MagicDuck/grug-far.nvim',
    opts = { headerMaxWidth = 80 },
    cmd = { 'GrugFar', 'GrugFarWithin' },
    keys = {
      {
        '<leader>sr',
        function()
          local grug = require 'grug-far'
          local ext = vim.bo.buftype == '' and vim.fn.expand '%:e'
          grug.open {
            transient = true,
            prefills = {
              filesFilter = ext and ext ~= '' and '*.' .. ext or nil,
            },
          }
        end,
        mode = { 'n', 'x' },
        desc = 'Search and replace',
      },
    },
  },

  { -- Pane manager
    'mrjones2014/smart-splits.nvim',
    lazy = false,
    config = function()
      local ss = require 'smart-splits'
      -- In herdr, hand off to herdr panes at the edge of Neovim's splits.
      -- herdr's smart-splits mod sends ctrl-h/j/k/l here when Neovim is focused.
      if vim.env.HC_TERMINAL_SOCKET then
        ss.setup {
          multiplexer_integration = false,
          at_edge = function(ctx)
            vim.system { 'herdr-app', 'do', 'pane.go:' .. ctx.direction }
          end,
        }
      end
      -- herdr's smart-splits mod sends keys to this socket.
      -- `hc keys` waits for 3 s of quiet after typing, so it lags.
      if vim.env.HC_TERMINAL_ID then
        local sock = '/tmp/nvim-herdr-' .. vim.env.USER .. '-' .. vim.env.HC_TERMINAL_ID .. '.sock'
        if not pcall(vim.fn.serverstart, sock) then
          os.remove(sock)
          pcall(vim.fn.serverstart, sock)
        end
      end
      vim.keymap.set({ 'n', 't' }, '<C-h>', ss.move_cursor_left, { desc = 'Move cursor left' })
      vim.keymap.set({ 'n', 't' }, '<C-j>', ss.move_cursor_down, { desc = 'Move cursor down' })
      vim.keymap.set({ 'n', 't' }, '<C-k>', ss.move_cursor_up, { desc = 'Move cursor up' })
      vim.keymap.set({ 'n', 't' }, '<C-l>', ss.move_cursor_right, { desc = 'Move cursor right' })
    end,
  },

  { -- UI toggles; see git utilites in git.lua
    'folke/snacks.nvim',
    priority = 1000,
    lazy = false,
    opts = {
      indent = {
        enabled = true,
        animate = {
          enabled = false,
        },
      },
      bigfile = { enabled = true },
      rename = { enabled = true },
    },
    keys = {
      { '<leader>rf', function() Snacks.rename.rename_file() end, desc = 'Rename File' },
    },
    init = function()
      vim.api.nvim_create_autocmd('User', {
        pattern = 'VeryLazy',
        callback = function()
          -- Toggle mappings
          Snacks.toggle.option('spell', { name = 'spelling' }):map '<leader>us'
          Snacks.toggle.option('wrap', { name = 'wrap' }):map '<leader>uw'
          Snacks.toggle.diagnostics({ name = 'diagnostics' }):map '<leader>ud'
          Snacks.toggle.inlay_hints():map '<leader>uh'
          Snacks.toggle.indent():map '<leader>ui'
          Snacks.toggle.dim():map '<leader>uD'
          Snacks.toggle
            .new({
              name = 'autoformat',
              get = function() return vim.g.autoformat ~= false end,
              set = function(state) vim.g.autoformat = state end,
            })
            :map '<leader>uf'
        end,
      })
    end,
  },

  { -- Pasting
    'HakonHarnes/img-clip.nvim',
    event = 'VeryLazy',
    opts = function()
      local template = function(opts)
        local path = opts.file_path:gsub('^public', '')
        path = path:gsub('\\', '/')
        path = path:gsub(' ', function(c) return string.format('%%%02X', string.byte(c)) end)
        return '![' .. opts.cursor .. '](' .. path .. ')'
      end

      return {
        default = {
          relative_to_current_file = false,
          prompt_for_file_name = true,
          dir_path = function() return 'public/' .. vim.fn.expand '%:t:r' end,
          file_name = '%Y-%m-%d-%H-%M-%S',
        },
        filetypes = {
          markdown = {
            url_encode_path = false,
            relative_template_path = false,
            template = template,
          },
          mdx = {
            url_encode_path = false,
            relative_template_path = false,
            template = template,
          },
          ['markdown.mdx'] = {
            url_encode_path = false,
            relative_template_path = false,
            template = template,
          },
        },
      }
    end,
    keys = {
      { '<leader>mi', '<cmd>PasteImage<cr>', desc = '[M]arkdown paste [I]mage', ft = { 'markdown', 'mdx', 'markdown.mdx' } },
    },
  },

  { -- Claude
    'coder/claudecode.nvim',
    opts = {},
    keys = {
      { '<leader>a', '', desc = '+ai', mode = { 'n', 'v' } },
      { '<leader>ac', '<cmd>ClaudeCode<cr>', desc = 'Toggle Claude' },
      { '<leader>cA', '<cmd>ClaudeCode<cr>', desc = 'Toggle Claude' },
      { '<leader>af', '<cmd>ClaudeCodeFocus<cr>', desc = 'Focus Claude' },
      { '<leader>ar', '<cmd>ClaudeCode --resume<cr>', desc = 'Resume Claude' },
      { '<leader>aC', '<cmd>ClaudeCode --continue<cr>', desc = 'Continue Claude' },
      { '<leader>ab', '<cmd>ClaudeCodeAdd %<cr>', desc = 'Add current buffer' },
      { '<leader>as', '<cmd>ClaudeCodeSend<cr>', mode = 'v', desc = 'Send to Claude' },
      {
        '<leader>as',
        '<cmd>ClaudeCodeTreeAdd<cr>',
        desc = 'Add file',
        ft = { 'NvimTree', 'neo-tree', 'oil' },
      },
      -- Diff management
      { '<leader>aa', '<cmd>ClaudeCodeDiffAccept<cr>', desc = 'Accept diff' },
      { '<leader>ad', '<cmd>ClaudeCodeDiffDeny<cr>', desc = 'Deny diff' },
    },
  },

  -- require 'kickstart.plugins.lint',

  -- Automatically add plugins from `lua/custom/plugins/*.lua`
  { import = 'custom.plugins' },
}, { ---@diagnostic disable-line: missing-fields
})
