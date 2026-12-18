return {
	"saghen/blink.cmp",
	version = "1.*",
	event = { "InsertEnter", "CmdlineEnter" },
	opts = {
		keymap = { preset = "default" },
		appearance = { nerd_font_variant = "mono", use_nvim_cmp_as_default = not vim.g.have_nerd_font },
		completion = { documentation = { auto_show = true } },
		sources = {
			default = { "lazydev", "lsp", "path", "snippets", "buffer" },
			providers = { lazydev = { name = "LazyDev", module = "lazydev.integrations.blink", score_offset = 100 } },
		},
		signature = { enabled = true },
	},
}
