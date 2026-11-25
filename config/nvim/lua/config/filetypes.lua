vim.filetype.add({
  filename = {
    ['yabairc'] = "bash",
    ['skhdrc'] = "bash",
  },
  pattern = {
    ['.*src/.*%.js'] = "javascriptreact",

    -- Squarespace templates:
    ['.*pages/.*%.page'] = "html",
    ['.*site%.region'] = "html",
    ['.*collections/.*%.item'] = "html",
    ['.*collections/.*%.list'] = "html",
    ['.*blocks/.*%.block'] = "html",
    ['.*pages/.*%.page%.conf'] = "json",
    ['.*collections/.*%.conf'] = "json",
    ['.*template%.conf'] = "json",
  },
})
