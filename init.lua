if vim.fn.has("nvim-0.13") == 0 then
	vim.api.nvim_echo({ { "This config requires Neovim 0.13 or newer.", "ErrorMsg" } }, true, {})
	return
end

vim.g.mapleader = " "
vim.g.maplocalleader = "\\"

require("config.options")
require("termi").setup()
require("config.keymaps")
require("config.lazy")
require("agents").setup()
