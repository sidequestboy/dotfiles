return {
  'catgoose/nvim-colorizer.lua',
  opts = {
    options = {
      parsers = {
        css = true,
        -- var(--x) is colored by the css_variables LSP, which also resolves variables from other files
        css_var = { enable = false },
        sass = { enable = true },
        tailwind = { enable = true },
      },
      display = {
        mode = 'background',
        -- handled per-client in lsp.lua so css_variables can still color var(--x)
        disable_document_color = false,
      },
    },
  },
}
