-- One interface for the coding agent CLIs you already use.
--
-- Agents run as their own installed CLIs, so they use the sign-ins and
-- subscriptions already on this machine. Nothing here reads, stores or
-- forwards credentials.

local termi = require("termi")

local M = {}

M.agents = {
	claude = { label = "Claude", cmd = { "claude" }, ask = { "claude", "-p" } },
	codex = { label = "Codex", cmd = { "codex" }, ask = { "codex", "exec", "--skip-git-repo-check" } },
	grok = { label = "Grok", cmd = { "grok" }, ask = { "grok", "-p" } },
}

M.default = "claude"

---@type table<string, { buf: integer, chan: integer }>
local sessions = {}

local function names()
	local out = vim.tbl_keys(M.agents)
	table.sort(out)
	return out
end

local function resolve(name)
	name = (name and name ~= "") and name or M.default
	local agent = M.agents[name]
	if not agent then
		vim.notify("Unknown agent: " .. name, vim.log.levels.ERROR)
		return nil
	end
	if vim.fn.executable(agent.cmd[1]) == 0 then
		vim.notify(agent.cmd[1] .. " is not on PATH", vim.log.levels.ERROR)
		return nil
	end
	return name, agent
end

local function alive(name)
	local s = sessions[name]
	return s and vim.api.nvim_buf_is_valid(s.buf) and vim.fn.jobwait({ s.chan }, 0)[1] == -1
end

local function open_window(buf)
	for _, win in ipairs(vim.api.nvim_list_wins()) do
		if vim.api.nvim_win_get_buf(win) == buf then
			vim.api.nvim_set_current_win(win)
			return win
		end
	end
	vim.cmd("botright vsplit")
	local win = vim.api.nvim_get_current_win()
	vim.api.nvim_win_set_config(win, { width = math.max(80, math.floor(vim.o.columns * 0.4)) })
	vim.api.nvim_win_set_buf(win, buf)
	vim.wo[win].number = false
	vim.wo[win].relativenumber = false
	vim.wo[win].signcolumn = "no"
	return win
end

local function start(name, agent, initial_prompt)
	local buf = vim.api.nvim_create_buf(false, false)
	open_window(buf)
	local cmd = vim.list_extend({}, agent.cmd)
	if initial_prompt then
		table.insert(cmd, initial_prompt)
	end
	local chan = vim.fn.jobstart(cmd, {
		term = true,
		cwd = vim.fn.getcwd(),
		on_exit = function()
			sessions[name] = nil
		end,
	})
	vim.api.nvim_buf_set_name(buf, "agent://" .. name)
	sessions[name] = { buf = buf, chan = chan }
	vim.cmd.startinsert()
end

--- Show or hide an agent's interactive session.
function M.toggle(name)
	local n, agent = resolve(name)
	if not (n and agent) then
		return
	end
	if alive(n) then
		local buf = sessions[n].buf
		local wins = vim.fn.win_findbuf(buf)
		if #wins > 0 and #vim.api.nvim_list_wins() > 1 then
			for _, w in ipairs(wins) do
				vim.api.nvim_win_close(w, false)
			end
		else
			open_window(buf)
			vim.cmd.startinsert()
		end
		return
	end
	start(n, agent)
end

--- Build context from the current buffer: an @path reference, plus the
--- selected lines when a range is given.
function M.context(line1, line2)
	local file = vim.api.nvim_buf_get_name(0)
	if file == "" or vim.bo.buftype ~= "" then
		return ""
	end
	local rel = vim.fn.fnamemodify(file, ":.")
	if not line1 then
		return "@" .. rel .. "\n\n"
	end
	local lines = vim.api.nvim_buf_get_lines(0, line1 - 1, line2, false)
	return string.format(
		"@%s (lines %d-%d):\n```%s\n%s\n```\n\n",
		rel,
		line1,
		line2,
		vim.bo.filetype,
		table.concat(lines, "\n")
	)
end

--- Send a prompt to an agent's interactive session, starting it if needed.
function M.send(name, text)
	local n, agent = resolve(name)
	if not (n and agent) then
		return
	end
	if not alive(n) then
		return start(n, agent, text)
	end
	local s = sessions[n]
	open_window(s.buf)
	-- Bracketed paste keeps multi-line prompts as one message.
	vim.fn.chansend(s.chan, "\27[200~" .. text .. "\27[201~")
	vim.defer_fn(function()
		if alive(n) then
			vim.fn.chansend(s.chan, "\r")
		end
	end, 80)
	vim.cmd.startinsert()
end

--- Run a single headless prompt and stream the answer into a scratch split.
function M.ask(name, text)
	local n, agent = resolve(name)
	if not (n and agent) then
		return
	end
	vim.cmd("botright new")
	local buf = vim.api.nvim_get_current_buf()
	vim.bo[buf].buftype = "nofile"
	vim.bo[buf].bufhidden = "wipe"
	vim.bo[buf].filetype = "markdown"
	vim.api.nvim_buf_set_name(buf, string.format("agent://%s/ask/%d", n, vim.uv.hrtime()))
	vim.api.nvim_buf_set_lines(buf, 0, -1, false, { "# " .. agent.label, "", "_thinking…_" })
	vim.keymap.set("n", "q", "<cmd>close<cr>", { buffer = buf })

	local chunks, errors = {}, {}
	local function render(done)
		if not vim.api.nvim_buf_is_valid(buf) then
			return
		end
		local body = vim.split(table.concat(chunks), "\n", { plain = true })
		if not done then
			table.insert(body, "_thinking…_")
		end
		vim.api.nvim_buf_set_lines(buf, 2, -1, false, body)
	end

	local cmd = vim.list_extend(vim.list_extend({}, agent.ask), { text })
	termi.set_state("working")
	vim.system(cmd, {
		cwd = vim.fn.getcwd(),
		stdin = "",
		stdout = function(_, data)
			if data then
				table.insert(chunks, data)
				vim.schedule(render)
			end
		end,
		stderr = function(_, data)
			if data then
				table.insert(errors, data)
			end
		end,
	}, function(res)
		vim.schedule(function()
			if res.code ~= 0 then
				table.insert(chunks, "\n\n_exited with code " .. res.code .. "_\n\n" .. table.concat(errors))
			end
			render(true)
			termi.set_state("idle")
		end)
	end)
end

local function prompt_then(fn, name, line1, line2)
	local ctx = M.context(line1, line2)
	local label = (M.agents[name or M.default] or {}).label or name
	vim.ui.input({ prompt = label .. " ❯ " }, function(input)
		if input and input ~= "" then
			fn(name, ctx .. input)
		end
	end)
end

function M.pick(cb)
	vim.ui.select(names(), {
		prompt = "Agent",
		format_item = function(n)
			return M.agents[n].label .. (n == M.default and " (default)" or "")
		end,
	}, function(choice)
		if choice then
			cb(choice)
		end
	end)
end

function M.setup(opts)
	opts = opts or {}
	M.agents = vim.tbl_deep_extend("force", M.agents, opts.agents or {})
	M.default = opts.default or vim.g.agent_default or M.default

	local complete = function()
		return names()
	end
	local function range(o)
		if o.range > 0 then
			return o.line1, o.line2
		end
	end

	vim.api.nvim_create_user_command("Agent", function(o)
		M.toggle(o.args)
	end, { nargs = "?", complete = complete, desc = "Toggle an agent session" })

	vim.api.nvim_create_user_command("AgentPrompt", function(o)
		local l1, l2 = range(o)
		if o.args ~= "" and #o.fargs > 1 and M.agents[o.fargs[1]] then
			local text = o.args:sub(#o.fargs[1] + 2)
			return M.send(o.fargs[1], M.context(l1, l2) .. text)
		end
		prompt_then(M.send, o.args ~= "" and o.args or nil, l1, l2)
	end, { nargs = "*", range = true, complete = complete, desc = "Prompt an agent session" })

	vim.api.nvim_create_user_command("AgentAsk", function(o)
		local l1, l2 = range(o)
		prompt_then(M.ask, o.args ~= "" and o.args or nil, l1, l2)
	end, { nargs = "?", range = true, complete = complete, desc = "One-shot agent answer" })

	vim.api.nvim_create_user_command("AgentDefault", function(o)
		local function set(n)
			M.default = n
			vim.notify("Default agent: " .. M.agents[n].label)
		end
		if o.args ~= "" then
			if M.agents[o.args] then
				set(o.args)
			end
		else
			M.pick(set)
		end
	end, { nargs = "?", complete = complete, desc = "Choose the default agent" })

	local map = vim.keymap.set
	map("n", "<leader>aa", function()
		M.toggle()
	end, { desc = "Agent: toggle default" })
	map("n", "<leader>ac", function()
		M.toggle("claude")
	end, { desc = "Agent: Claude" })
	map("n", "<leader>ax", function()
		M.toggle("codex")
	end, { desc = "Agent: Codex" })
	map("n", "<leader>ag", function()
		M.toggle("grok")
	end, { desc = "Agent: Grok" })
	map("n", "<leader>as", "<cmd>AgentDefault<cr>", { desc = "Agent: set default" })
	map("n", "<leader>ap", "<cmd>AgentPrompt<cr>", { desc = "Agent: prompt (with file)" })
	map("x", "<leader>ap", ":AgentPrompt<cr>", { desc = "Agent: prompt selection" })
	map("n", "<leader>aq", "<cmd>AgentAsk<cr>", { desc = "Agent: quick ask" })
	map("x", "<leader>aq", ":AgentAsk<cr>", { desc = "Agent: quick ask selection" })
	map({ "n", "x" }, "<leader>aP", function()
		local mode = vim.fn.mode()
		local l1, l2
		if mode:match("[vV\22]") then
			l1, l2 = vim.fn.line("v"), vim.fn.line(".")
			if l1 > l2 then
				l1, l2 = l2, l1
			end
			vim.api.nvim_feedkeys(vim.keycode("<Esc>"), "nx", false)
		end
		M.pick(function(n)
			prompt_then(M.send, n, l1, l2)
		end)
	end, { desc = "Agent: pick agent and prompt" })
end

return M
