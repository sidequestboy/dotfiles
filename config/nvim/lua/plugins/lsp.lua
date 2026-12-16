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
      -- css_variable_lsp scans the project after starting, so its first documentColor reply can be empty,
      -- and nvim-highlight-colors only asks again on edits, scrolls and BufEnter. Retry until it
      -- has colors, then have nvim-highlight-colors redraw.
      local function refresh_css_var_colors(client, bufnr, tries)
        if tries == 0 or not vim.api.nvim_buf_is_valid(bufnr) then
          return
        end
        local params = { textDocument = vim.lsp.util.make_text_document_params(bufnr) }
        client:request('textDocument/documentColor', params, function(err, result)
          if not err and result and #result > 0 then
            local highlight_colors = require 'nvim-highlight-colors'
            if highlight_colors.is_active() then
              highlight_colors.turnOn()
            end
          else
            vim.defer_fn(function()
              refresh_css_var_colors(client, bufnr, tries - 1)
            end, 500)
          end
        end, bufnr)
      end

      vim.api.nvim_create_autocmd('LspAttach', {
        group = vim.api.nvim_create_augroup('lsp-attach-keymaps', { clear = true }),
        callback = function(args)
          -- nvim-highlight-colors draws LSP colors itself, so turn off nvim's built-in ones
          local client = vim.lsp.get_client_by_id(args.data.client_id)
          if client then
            vim.lsp.document_color.enable(false, { bufnr = args.buf, client_id = client.id })
            if client.name == 'css_variable_lsp' then
              refresh_css_var_colors(client, args.buf, 20)
            end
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

      -- https://github.com/lmn451/css-lsp-rust, not in mason: release binary installed to ~/.local/bin
      vim.lsp.config('css_variable_lsp', {
        cmd = {
          'css-variable-lsp',
          '--no-suggest-exact-color-variables',
          -- Keep the default exclusions and skip Next's compiled copies of the stylesheets.
          '--ignore-globs=**/node_modules/**,**/dist/**,**/out/**,**/.git/**,**/.next/**',
        },
        filetypes = { 'css', 'scss', 'sass', 'less', 'html', 'vue', 'svelte', 'astro' },
        root_markers = { { 'package-lock.json', 'yarn.lock', 'pnpm-lock.yaml', 'bun.lock', 'bun.lockb' }, '.git' },
        on_init = require 'config.radix_tokens',
        -- v0.3.10's flag disables the quick fix but still publishes the diagnostic.
        handlers = {
          ['textDocument/publishDiagnostics'] = function(err, result, ctx, config)
            if result and result.diagnostics then
              result.diagnostics = vim.tbl_filter(function(diagnostic)
                return diagnostic.code ~= 'css-variable-lsp.literal-color-replaceable'
              end, result.diagnostics)
            end
            return vim.lsp.diagnostic.on_publish_diagnostics(err, result, ctx, config)
          end,
        },
      })
      vim.lsp.enable 'css_variable_lsp'

      -- Ensure these servers are installed; installed servers are enabled automatically
      require('mason-lspconfig').setup {
        ensure_installed = {
          'basedpyright',
          'biome',
          'cssls',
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
