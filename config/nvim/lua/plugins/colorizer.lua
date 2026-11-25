return {
  'catgoose/nvim-colorizer.lua',
  opts = {
    options = {
      parsers = {
        css = true,
        sass = { enable = true },
        tailwind = { enable = true },
      },
      display = {
        mode = 'background',
      },
    },
  },
}
