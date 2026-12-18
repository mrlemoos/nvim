-- Integration with Termi (github.com/mrlemoos/Termi).
--
-- * Reads ~/.config/termi/settings to match the terminal: transparent
--   background when glass is on, Nerd Font icons only when the font has them.
-- * Reports agent work started from nvim to Termi's companion through
--   $TERMI_STATE_DIR/$TERMI_TAB (idle | working | input).
-- * Dragging a file from Termi's tree (⌘B) pastes "@path"; in normal mode
--   that opens the file instead of inserting text.

local M = {}

M.active = vim.env.TERM_PROGRAM == "Termi"
M.settings = {}

local function read_settings()
	local path = vim.fs.joinpath(vim.env.XDG_CONFIG_HOME or (vim.env.HOME .. "/.config"), "termi", "settings")
	local f = io.open(path, "r")
	if not f then
		return {}
	end
	local out = {}
	for line in f:lines() do
		local k, v = line:match("^%s*([%w_]+)%s*=%s*(.-)%s*$")
		if k then
			out[k] = v
		end
	end
	f:close()
	return out
end

--- Tell Termi's companion what this tab is doing.
---@param state "idle"|"working"|"input"
function M.set_state(state)
	local dir, tab = vim.env.TERMI_STATE_DIR, vim.env.TERMI_TAB
	if not (M.active and dir and tab) then
		return
	end
	M.last_state = state
	local f = io.open(dir .. "/" .. tab, "w")
	if f then
		f:write(state)
		f:close()
	end
end

local function open_dropped_paths()
	local orig = vim.paste
	vim.paste = function(lines, phase)
		if vim.api.nvim_get_mode().mode == "n" and phase == -1 then
			local paths = {}
			for _, l in ipairs(lines) do
				for p in l:gmatch("@(%S+)") do
					table.insert(paths, p)
				end
			end
			local all_files = #paths > 0
			for _, p in ipairs(paths) do
				if not vim.uv.fs_stat(vim.fn.expand(p)) then
					all_files = false
				end
			end
			if all_files then
				for _, p in ipairs(paths) do
					vim.cmd.edit(vim.fn.fnameescape(p))
				end
				return true
			end
		end
		return orig(lines, phase)
	end
end

function M.setup()
	if vim.g.have_nerd_font == nil then
		vim.g.have_nerd_font = false
	end
	if not M.active then
		return
	end
	M.settings = read_settings()
	local font = (M.settings.font or ""):lower()
	-- Termi bundles MesloLGS Nerd Font Mono; it is the default when no font is set.
	vim.g.have_nerd_font = font == "" or font:find("nerd") ~= nil
	vim.g.termi_transparent = M.settings.glass ~= nil and M.settings.glass ~= "off"
	open_dropped_paths()
	vim.api.nvim_create_autocmd("VimLeavePre", {
		callback = function()
			if M.last_state and M.last_state ~= "idle" then
				M.set_state("idle")
			end
		end,
	})
end

return M
