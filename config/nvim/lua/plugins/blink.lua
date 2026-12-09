return {
  'saghen/blink.cmp',
  version = '1.*',
  dependencies = {
    -- Adds a number of user-friendly snippets
    'rafamadriz/friendly-snippets',
    {
      'jdrupal-dev/css-vars.nvim',
      -- later commits need blink.cmp v2
      commit = '0615782',
      dependencies = { 'nvim-lua/plenary.nvim' },
      enabled = function()
        return vim.fn.executable 'rg' == 1
      end,
    },
  },
  opts = {
    keymap = {
      preset = 'none',
      ['<C-n>'] = { 'select_next', 'show' },
      ['<C-p>'] = { 'select_prev', 'fallback' },
      ['<C-d>'] = { 'scroll_documentation_down', 'fallback' },
      ['<C-u>'] = { 'scroll_documentation_up', 'fallback' },
      ['<CR>'] = { 'accept', 'fallback' },
      ['<C-e>'] = { 'select_and_accept', 'fallback' },
      ['<C-c>'] = { 'cancel', 'fallback' },
      ['<Tab>'] = { 'snippet_forward', 'select_and_accept', 'fallback' },
      ['<S-Tab>'] = { 'snippet_backward', 'cancel', 'fallback' },
    },
    completion = {
      list = { selection = { preselect = false } },
      documentation = { auto_show = true },
      ghost_text = { enabled = true, show_without_selection = true },
    },
    cmdline = { enabled = false },
    sources = {
      default = { 'snippets', 'lsp', 'css_vars', 'path', 'buffer' },
      per_filetype = {
        lua = { inherit_defaults = true, 'lazydev' },
      },
      providers = {
        path = {
          should_show_items = function(ctx)
            local before = ctx.line:sub(1, ctx.cursor[2])
            return not before:match '[\'"]@/[^\'"]*$'
          end,
        },
        snippets = {
          should_show_items = function(ctx)
            -- keep blink's default: no snippets right after a trigger character like "." or "/"
            if ctx.trigger.initial_kind == 'trigger_character' then
              return false
            end
            local ok, node = pcall(vim.treesitter.get_node)
            if not ok or not node then
              return true
            end
            local t = node:type()
            return t ~= 'string' and t ~= 'string_fragment'
          end,
          -- remove duplicates if I have a custom snippet defined.
          transform_items = function(_, items)
            local seen, out = {}, {}
            for _, item in ipairs(items) do
              if not seen[item.label] then
                seen[item.label] = true
                table.insert(out, item)
              end
            end
            return out
          end,
        },
        lazydev = {
          name = 'LazyDev',
          module = 'lazydev.integrations.blink',
          score_offset = 100,
        },
        css_vars = {
          name = 'css-vars',
          module = 'css-vars.blink',
          enabled = function()
            return vim.tbl_contains({ 'javascript', 'javascriptreact', 'typescript', 'typescriptreact' }, vim.bo.filetype)
          end,
          opts = {
            -- WARNING: The search is not optimized to look for variables in JS files.
            -- If you change the search_extensions you might get false positives and weird completion results.
            search_extensions = { '.js', '.ts', '.jsx', '.tsx' },
          },
        },
      },
    },
  },
}
