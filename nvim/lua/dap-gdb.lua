-- Generic GDB (native DAP) adapter. Everything project-specific lives in the
-- repository's .vscode/launch.json; this module only understands a small set
-- of extensions on top of the standard launch/attach fields:
--
--   envFile   path to a KEY=VALUE file with environment variables
--   env       per-configuration environment variables (override envFile)
--   asan      preload the installed clang ASAN runtime
--   debugger  debugger executable, e.g. "rust-gdb"
--
-- Environment variables are applied through 'set environment' rather than the
-- DAP 'env' argument, because GDB replaces the entire inferior environment
-- when 'env' is given, while 'set environment' only overrides the named
-- variables and leaves the inherited environment intact.

local M = {}

-- resolve the ASAN runtime path for the currently installed clang, so clang
-- version bumps don't break asan runs. 'clang --print-file-name' echoes the
-- name back unchanged when it can't find the file, so check that too.
local function resolve_clang_asan_lib()
	local name = "libclang_rt.asan-x86_64.so"
	local out = vim.trim(vim.fn.system({ "clang", "--print-file-name=" .. name }))
	if vim.v.shell_error ~= 0 or out == "" or out == name then
		return nil
	end

	return out
end

local function unquote(value)
	local first = value:sub(1, 1)
	if (first == '"' or first == "'") and value:sub(-1) == first then
		return value:sub(2, -2)
	end

	return value
end

-- parse the subset of dotenv syntax that matters for debug environments:
-- blank lines, '#' comments, KEY=VALUE, and optional surrounding quotes
local function parse_env_file(path)
	local env = {}
	local file = io.open(path, "r")
	if not file then
		vim.notify("dap: could not read env file: " .. path, vim.log.levels.WARN)
		return env
	end

	for raw_line in file:lines() do
		local line = vim.trim(raw_line)
		if line ~= "" and not line:match("^#") then
			local name, value = line:match("^([%w_]+)%s*=%s*(.*)$")
			if not name then
				name, value = line:match("^export%s+([%w_]+)%s*=%s*(.*)$")
			end

			if name then
				env[name] = unquote(value)
			end
		end
	end

	file:close()
	return env
end

local function env_args(env)
	local names = vim.tbl_keys(env)
	table.sort(names)

	local args = {}
	for _, name in ipairs(names) do
		local value = env[name]
		if value ~= nil then
			table.insert(args, "--eval-command")
			table.insert(args, ("set environment %s=%s"):format(name, value))
		end
	end

	return args
end

local BASE_ARGS = {
	"--interpreter=dap",
	"--eval-command",
	"set print pretty on",
	"--eval-command",
	"set breakpoint pending on",
	"--eval-command",
	"set sysroot /",
}

function M.adapter(config)
	local env = {}

	if config.envFile then
		env = parse_env_file(config.envFile)
	end

	if config.env then
		env = vim.tbl_extend("force", env, vim.deepcopy(config.env))
	end

	if config.asan and not env.LD_PRELOAD then
		local lib = resolve_clang_asan_lib()
		if lib then
			env.LD_PRELOAD = lib
		else
			vim.notify("dap: could not resolve libclang_rt.asan-x86_64.so, ASAN will be disabled", vim.log.levels.WARN)
		end
	end

	local args = vim.deepcopy(BASE_ARGS)
	vim.list_extend(args, env_args(env))

	return {
		type = "executable",
		command = config.debugger or "gdb",
		args = args,
		-- env is already applied through 'set environment'; leaving 'env' in
		-- the configuration would make GDB replace the whole environment.
		-- the other keys are nvim-side extensions GDB has no use for.
		enrich_config = function(configuration, on_config)
			local final = vim.deepcopy(configuration)
			final.env = nil
			final.envFile = nil
			final.asan = nil
			final.debugger = nil
			on_config(final)
		end,
	}
end

return M
