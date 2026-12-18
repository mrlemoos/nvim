local o = vim.opt

o.number = true
o.relativenumber = true
o.signcolumn = "yes"
o.cursorline = true
o.termguicolors = true
o.mouse = "a"
o.clipboard = "unnamedplus"
o.undofile = true
o.ignorecase = true
o.smartcase = true
o.splitright = true
o.splitbelow = true
o.scrolloff = 8
o.updatetime = 250
o.timeoutlen = 400
o.expandtab = true
o.shiftwidth = 2
o.tabstop = 2
o.wrap = false
o.title = true
o.titlestring = "nvim %t"
o.laststatus = 3
o.showmode = false
o.inccommand = "split"
o.winborder = "rounded"

vim.diagnostic.config({
	severity_sort = true,
	virtual_text = { spacing = 2, source = "if_many" },
	float = { source = "if_many" },
})

vim.api.nvim_create_autocmd("TextYankPost", {
	callback = function()
		vim.hl.on_yank()
	end,
})
