local servers = {
	"lua_ls",
	"vtsls",
	"eslint",
	"jsonls",
	"html",
	"cssls",
	"tailwindcss",
	"bashls",
	"pyright",
	"rust_analyzer",
	"yamlls",
	"marksman",
	"svelte",
	"astro",
	"expert", -- Elixir (official server; needs elixir on PATH)
	"elp", -- Erlang Language Platform (needs erl on PATH)
}

return {
	{ "mason-org/mason.nvim", cmd = "Mason", opts = {} },
	{
		"mason-org/mason-lspconfig.nvim",
		event = { "BufReadPre", "BufNewFile" },
		dependencies = { "mason-org/mason.nvim", "neovim/nvim-lspconfig", "saghen/blink.cmp" },
		config = function()
			vim.lsp.config("*", { capabilities = require("blink.cmp").get_lsp_capabilities() })
			vim.lsp.config("lua_ls", {
				settings = { Lua = { completion = { callSnippet = "Replace" }, format = { enable = false } } },
			})
			require("mason-lspconfig").setup({ ensure_installed = servers, automatic_enable = true })

			vim.api.nvim_create_autocmd("LspAttach", {
				callback = function(ev)
					local function map(lhs, rhs, desc, mode)
						vim.keymap.set(mode or "n", lhs, rhs, { buffer = ev.buf, desc = desc })
					end
					map("gd", function()
						Snacks.picker.lsp_definitions()
					end, "Definition")
					map("gr", function()
						Snacks.picker.lsp_references()
					end, "References")
					map("gI", function()
						Snacks.picker.lsp_implementations()
					end, "Implementation")
					map("gy", function()
						Snacks.picker.lsp_type_definitions()
					end, "Type definition")
					map("<leader>ls", function()
						Snacks.picker.lsp_symbols()
					end, "Symbols")
					map("<leader>lr", vim.lsp.buf.rename, "Rename")
					map("<leader>la", vim.lsp.buf.code_action, "Code action", { "n", "x" })
					map("<leader>ld", vim.diagnostic.open_float, "Line diagnostics")
					map("<leader>li", "<cmd>checkhealth vim.lsp<cr>", "LSP info")
				end,
			})
		end,
	},
	{
		"folke/lazydev.nvim",
		ft = "lua",
		opts = { library = { { path = "${3rd}/luv/library", words = { "vim%.uv" } }, "snacks.nvim" } },
	},
}
