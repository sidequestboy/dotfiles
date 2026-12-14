return {
  {
    -- LSP Configuration & Plugins
    'neovim/nvim-lspconfig',
    event = { 'BufReadPre', 'BufNewFile' },
    dependencies = {
      -- Automatically install LSPs to stdpath for neovim
      { 'mason-org/mason.nvim', opts = {} },
      'mason-org/mason-lspconfig.nvim',

      -- Useful status updates for LSP
      { 'j-hui/fidget.nvim', opts = {} },
    },
    config = function()
      vim.api.nvim_create_autocmd('LspAttach', {
        group = vim.api.nvim_create_augroup('lsp-attach-keymaps', { clear = true }),
        callback = function(args)
          -- colorizer handles colors; only css_variables can resolve var(--x) defined in other files
          local client = vim.lsp.get_client_by_id(args.data.client_id)
          if client and client.name ~= 'css_variables' then
            vim.lsp.document_color.enable(false, { bufnr = args.buf, client_id = client.id })
          end

          local nmap = function(keys, func, desc, opts)
            opts = vim.tbl_extend('force', { buffer = args.buf, desc = 'LSP: ' .. desc }, opts or {})
            vim.keymap.set('n', keys, func, opts)
          end

          nmap('<leader>rn', vim.lsp.buf.rename, '[R]e[n]ame')
          nmap('<leader>ca', vim.lsp.buf.code_action, '[C]ode [A]ction')

          nmap('gd', vim.lsp.buf.definition, '[G]oto [D]efinition')
          -- nowait: don't wait for the built-in grn/gra/grr/gri mappings
          nmap('gr', function()
            Snacks.picker.lsp_references()
          end, '[G]oto [R]eferences', { nowait = true })
          nmap('gI', vim.lsp.buf.implementation, '[G]oto [I]mplementation')
          nmap('<leader>D', vim.lsp.buf.type_definition, 'Type [D]efinition')
          nmap('<leader>ds', function()
            Snacks.picker.lsp_symbols()
          end, '[D]ocument [S]ymbols')
          nmap('<leader>ws', function()
            Snacks.picker.lsp_workspace_symbols()
          end, '[W]orkspace [S]ymbols')

          -- Lesser used LSP functionality
          nmap('gD', vim.lsp.buf.declaration, '[G]oto [D]eclaration')
          nmap('<leader>wa', vim.lsp.buf.add_workspace_folder, '[W]orkspace [A]dd Folder')
          nmap('<leader>wr', vim.lsp.buf.remove_workspace_folder, '[W]orkspace [R]emove Folder')
          nmap('<leader>wl', function()
            print(vim.inspect(vim.lsp.buf.list_workspace_folders()))
          end, '[W]orkspace [L]ist Folders')
        end,
      })

      vim.lsp.config('cssls', {
        settings = {
          css = {
            lint = {
              unknownAtRules = 'ignore',
            },
          },
        },
      })

      vim.lsp.config('lua_ls', {
        settings = {
          Lua = {
            workspace = { checkThirdParty = false },
            telemetry = { enable = false },
          },
        },
      })

      vim.lsp.config('sourcekit', {
        capabilities = {
          workspace = {
            didChangeWatchedFiles = {
              dynamicRegistration = true,
            },
          },
        },
      })
      -- sourcekit ships with Xcode, so it isn't installed through mason
      vim.lsp.enable 'sourcekit'

      -- Ensure these servers are installed; installed servers are enabled automatically
      require('mason-lspconfig').setup {
        ensure_installed = {
          'basedpyright',
          'biome',
          'cssls',
          'css_variables',
          'eslint',
          'lua_ls',
          'svelte',
          'tailwindcss',
          'ts_ls',
        },
      }
    end,
  },

  -- Lua LSP setup for the neovim config and plugins
  { 'folke/lazydev.nvim', ft = 'lua', opts = {} },
}
