-- The CSS server can't infer the React theme from a CSS module. Give it one
-- accent scale for previews, keeping the other Radix tokens available.
local function read(path)
  if vim.fn.filereadable(path) == 1 then
    return table.concat(vim.fn.readfile(path), '\n')
  end
end

local function preview(root, tokens)
  local layout = read(root .. '/app/layout.tsx') or read(root .. '/src/app/layout.tsx')
  local theme = layout and layout:match '<Theme%s[^>]*>'
  local accent = theme and theme:match [=[accentColor%s*=%s*["'](%l+)["']]=]
  if not accent then
    return
  end

  local base = read(tokens .. '/base.css')
  local palette = read(tokens .. '/colors/' .. accent .. '.css')
  if not base or not palette then
    return
  end

  -- Use the sRGB hex declarations rather than the later display-p3 overrides.
  local dark = theme:match [=[appearance%s*=%s*["']dark["']]=]
  local block = palette:match(dark and '%.dark%-theme%s*{([^}]+)}' or '%.light%-theme%s*{([^}]+)}')
  if not block or not base:find("[data-accent-color='" .. accent .. "']", 1, true) then
    return
  end
  local colors = {}
  for name, hex in block:gmatch '(%-%-[%w-]+):%s*(#%x+)' do
    colors[name] = hex
  end
  base = base:gsub("%[data%-accent%-color='(%l+)'%]%s*{([^}]*)}", function(name, declarations)
    if name ~= accent then
      return ''
    end
    return ':root {' .. declarations:gsub('var%((%-%-[%w-]+)%)', colors) .. '}'
  end)

  local dir = vim.fn.stdpath 'cache' .. '/radix-tokens/' .. vim.fn.sha256(root)
  vim.fn.mkdir(dir, 'p')
  if vim.fn.writefile(vim.split(base, '\n'), dir .. '/base.css') == 0 then
    return dir
  end
end

return function(client)
  local root = client.root_dir
  local tokens = root and root .. '/node_modules/@radix-ui/themes/tokens'
  if not tokens or not vim.uv.fs_stat(tokens) then
    return
  end
  local dir = preview(root, tokens)
  client.workspace_folders = client.workspace_folders or {}
  for _, path in ipairs(dir and { dir, tokens .. '/colors' } or { tokens }) do
    table.insert(client.workspace_folders, { uri = vim.uri_from_fname(path), name = path })
  end
end
