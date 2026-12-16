return {
  'brenoprata10/nvim-highlight-colors',
  opts = {
    render = 'virtual',
    virtual_symbol = '\u{f0764}',
    virtual_symbol_position = 'eow',
    virtual_symbol_prefix = ' ',
    virtual_symbol_suffix = '',
    -- var(--x) comes from the css_variable_lsp server instead, which also resolves variables from other files
    enable_var_usage = false,
    -- Bare HSL detection mistakes box-shadow offsets like 0 0 0 for black.
    enable_hsl_without_function = false,
    enable_tailwind = true,
  },
}
