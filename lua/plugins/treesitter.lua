-- Tree-sitter highlighting. Parsers are compiled locally with the tree-sitter CLI.
local parsers = {
	-- Shipped with Neovim; installed again so parsers and queries stay in sync.
	"c",
	"lua",
	"markdown",
	"markdown_inline",
	"query",
	"vim",
	"vimdoc",
	-- Web
	"astro",
	"css",
	"html",
	"javascript",
	"jsdoc",
	"json",
	"svelte",
	"tsx",
	"typescript",
	-- Elixir / Erlang
	"eex",
	"elixir",
	"erlang",
	"heex",
	-- Other
	"bash",
	"python",
	"rust",
	"toml",
	"yaml",
}

return {
	"nvim-treesitter/nvim-treesitter",
	branch = "main",
	lazy = false,
	build = ":TSUpdate",
	config = function()
		require("nvim-treesitter").install(parsers)

		vim.api.nvim_create_autocmd("FileType", {
			group = vim.api.nvim_create_augroup("treesitter_start", { clear = true }),
			callback = function(ev)
				local lang = vim.treesitter.language.get_lang(vim.bo[ev.buf].filetype)
				if not (lang and vim.treesitter.language.add(lang)) then
					return
				end
				vim.treesitter.start(ev.buf, lang)
				vim.bo[ev.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
			end,
		})
	end,
}
