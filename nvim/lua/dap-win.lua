local M = {}

local function winpath(p)
	return (vim.fn.expand(p):gsub("\\", "/"))
end

local function setup_adapter()
	local codelldb = winpath(vim.fn.stdpath("data") .. "/mason/packages/codelldb/extension/adapter/codelldb.exe")
	if not vim.uv.fs_stat(codelldb) then
		vim.notify("dap: codelldb not found at " .. codelldb, vim.log.levels.WARN)
		return
	end

	-- point straight at the adapter executable; mason's 'codelldb.cmd' shim
	-- cannot be spawned directly on Windows
	require("dap").adapters.codelldb = {
		type = "server",
		port = "${port}",
		executable = {
			command = codelldb,
			args = { "--port", "${port}" },
			detached = false,
		},
	}
end

function M.setup()
	setup_adapter()
end

return M
