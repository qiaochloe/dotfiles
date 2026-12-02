return {
  {
    'stevearc/conform.nvim',
    optional = true,
    opts = {
      formatters = {
        ['markdown-toc'] = {
          condition = function(_, ctx)
            for _, line in ipairs(vim.api.nvim_buf_get_lines(ctx.buf, 0, -1, false)) do
              if line:find '<!%-%- toc %-%->' then return true end
            end
          end,
        },
      },
      formatters_by_ft = {
        ['markdown'] = { 'markdown-toc' },
        ['markdown.mdx'] = { 'markdown-toc' },
      },
    },
  },
  {
    'mason-org/mason.nvim',
    opts = { ensure_installed = { 'markdown-toc' } },
  },
  {
    'nvimtools/none-ls.nvim',
    optional = true,
    opts = function(_, opts)
      local nls = require 'null-ls'
      opts.sources = vim.list_extend(opts.sources or {}, {
        nls.builtins.diagnostics.markdownlint_cli2,
      })
    end,
  },
  {
    'neovim/nvim-lspconfig',
    opts = {
      servers = {
        marksman = {
          filetypes = { 'markdown', 'markdown.mdx' },
        },
        mdx_analyzer = {
          init_options = {
            typescript = {
              tsdk = vim.fn.expand '~/.local/share/nvim/mason/packages/typescript-language-server/node_modules/typescript/lib',
            },
          },
        },
      },
    },
  },

  -- Markdown tables
  {
    'Myzel394/easytables.nvim',
    cmd = { 'EasyTablesCreateNew', 'EasyTablesImportThisTable' },
    keys = {
      {
        '<leader>mtn',
        function()
          local size = vim.fn.input 'Table size (e.g. 3x4 or 5): '
          if size ~= '' then vim.cmd('EasyTablesCreateNew ' .. size) end
        end,
        desc = '[M]arkdown [T]able [N]ew',
      },
      {
        '<leader>mte',
        '<cmd>EasyTablesImportThisTable<cr>',
        desc = '[M]arkdown [T]able [E]dit',
      },
    },
    opts = {
      set_mappings = function(buf)
        local function map(mode, lhs, rhs) vim.api.nvim_buf_set_keymap(buf, mode, lhs, rhs, {}) end

        -- Move between cells
        map('n', 'h', ':JumpLeft<CR>')
        map('n', 'j', ':JumpDown<CR>')
        map('n', 'k', ':JumpUp<CR>')
        map('n', 'l', ':JumpRight<CR>')

        -- Swap current cell with neighbor
        map('n', 'H', ':SwapWithLeftCell<CR>')
        map('n', 'J', ':SwapWithLowerCell<CR>')
        map('n', 'K', ':SwapWithUpperCell<CR>')
        map('n', 'L', ':SwapWithRightCell<CR>')

        -- Swap columns / rows
        map('n', '<C-h>', ':SwapWithLeftColumn<CR>')
        map('n', '<C-j>', ':SwapWithLowerRow<CR>')
        map('n', '<C-k>', ':SwapWithUpperRow<CR>')
        map('n', '<C-l>', ':SwapWithRightColumn<CR>')

        -- Next / previous cell
        map('n', '<Tab>', ':JumpToNextCell<CR>')
        map('n', '<S-Tab>', ':JumpToPreviousCell<CR>')

        -- Insert / delete rows and columns
        map('n', '<', ':InsertColumnLeft<CR>')
        map('n', '>', ':InsertColumnRight<CR>')
        map('n', 'O', ':InsertRowAbove<CR>')
        map('n', 'o', ':InsertRowBelow<CR>')
        map('n', 'dc', ':DeleteColumn<CR>')
        map('n', 'dr', ':DeleteRow<CR>')

        -- Toggle header
        map('n', 'gh', ':ToggleHeader<CR>')

        -- Save / quit
        map('n', '<CR>', ':ExportTable<CR>')
        map('n', 'q', ':q<CR>')
      end,
    },
  },

  -- Markdown preview
  {
    'iamcco/markdown-preview.nvim',
    cmd = { 'MarkdownPreviewToggle', 'MarkdownPreview', 'MarkdownPreviewStop' },
    init = function() vim.g.mkdp_auto_close = 0 end,
    build = function()
      require('lazy').load { plugins = { 'markdown-preview.nvim' } }
      vim.fn['mkdp#util#install']()
    end,
    keys = {
      {
        '<leader>mp',
        ft = 'markdown',
        '<cmd>MarkdownPreviewToggle<cr>',
        desc = 'Markdown Preview',
      },
    },
    config = function() vim.cmd [[do FileType]] end,
  },

  -- Markdown to PDF
  {
    'arminveres/md-pdf.nvim',
    branch = 'main',
    ft = { 'markdown', 'mdx', 'markdown.mdx' },
    keys = {
      {
        '<leader>mf',
        function() require('md-pdf').convert_md_to_pdf() end,
        desc = '[M]arkdown to PD[F]',
        ft = { 'markdown', 'mdx', 'markdown.mdx' },
      },
    },
    opts = {
      margins = '1in',
      highlight = 'tango',
      toc = false,
      title_page = false,
      pdf_engine = 'pdflatex',
      -- Cap image size to the page so large images don't overflow the PDF.
      pandoc_user_args = { '--include-in-header=' .. vim.fn.stdpath 'config' .. '/assets/md-pdf-header.tex' },
    },
  },

  -- {
  --   "MeanderingProgrammer/render-markdown.nvim",
  --   opts = {
  --     code = {
  --       sign = false,
  --       width = "block",
  --       right_pad = 1,
  --     },
  --     heading = {
  --       sign = false,
  --       icons = {},
  --     },
  --   },
  --   ft = { "markdown", "norg", "rmd", "org" },
  --   config = function(_, opts)
  --     require("render-markdown").setup(opts)
  --     Snacks.toggle({
  --       name = "Render Markdown",
  --       get = function()
  --         return require("render-markdown.state").enabled
  --       end,
  --       set = function(enabled)
  --         local m = require("render-markdown")
  --         if enabled then
  --           m.enable()
  --         else
  --           m.disable()
  --         end
  --       end,
  --     }):map("<leader>um")
  --   end,
  -- },

  -- MDX
  {
    'davidmh/mdx.nvim',
    dependencies = { 'nvim-treesitter/nvim-treesitter' },
  },
  {
    'mason-org/mason.nvim',
    opts = { ensure_installed = { 'mdx-analyzer' } },
  },
}
