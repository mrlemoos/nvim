return {
	{
		"folke/tokyonight.nvim",
		lazy = false,
		priority = 1000,
		config = function()
			require("tokyonight").setup({
				style = "night",
				-- Follow Termi's glass mode so the terminal's translucency shows through.
				transparent = vim.g.termi_transparent == true,
				styles = vim.g.termi_transparent and { sidebars = "transparent", floats = "transparent" } or {},
			})
			vim.cmd.colorscheme("tokyonight")
		end,
	},
	{
		"nvim-lualine/lualine.nvim",
		event = "VeryLazy",
		opts = function()
			local nerd = vim.g.have_nerd_font
			return {
				options = {
					theme = "tokyonight",
					icons_enabled = nerd,
					globalstatus = true,
					section_separators = nerd and { left = "", right = "" } or "",
					component_separators = nerd and { left = "", right = "" } or "|",
				},
			}
		end,
	},
	{
		"folke/which-key.nvim",
		event = "VeryLazy",
		opts = {
			preset = "helix",
			icons = { mappings = vim.g.have_nerd_font },
			spec = {
				{ "<leader>a", group = "agents" },
				{ "<leader>f", group = "find" },
				{ "<leader>g", group = "git" },
				{ "<leader>l", group = "lsp" },
			},
		},
	},
	{
		"folke/snacks.nvim",
		priority = 900,
		lazy = false,
		opts = {
			input = { enabled = true },
			picker = { enabled = true, ui_select = true },
			notifier = { enabled = true },
			lazygit = { enabled = true },
			indent = { enabled = true },
		},
		keys = {
			{
				"<leader><space>",
				function()
					Snacks.picker.smart()
				end,
				desc = "Find files",
			},
			{
				"<leader>ff",
				function()
					Snacks.picker.files()
				end,
				desc = "Files",
			},
			{
				"<leader>fg",
				function()
					Snacks.picker.grep()
				end,
				desc = "Grep",
			},
			{
				"<leader>fb",
				function()
					Snacks.picker.buffers()
				end,
				desc = "Buffers",
			},
			{
				"<leader>fr",
				function()
					Snacks.picker.recent()
				end,
				desc = "Recent",
			},
			{
				"<leader>fh",
				function()
					Snacks.picker.help()
				end,
				desc = "Help",
			},
			{
				"<leader>fd",
				function()
					Snacks.picker.diagnostics()
				end,
				desc = "Diagnostics",
			},
		},
	},
}
