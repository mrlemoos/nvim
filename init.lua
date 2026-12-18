vim.g.mapleader = " "
vim.g.maplocalleader = "\\"

require("config.options")
require("termi").setup()
require("config.keymaps")
require("config.lazy")
require("agents").setup()
