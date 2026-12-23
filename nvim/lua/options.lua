--------------------------------------------------------------------------------
-- appearance
--------------------------------------------------------------------------------

-- enable nerd fonts
vim.g.have_nerd_font = true

-- 24-bit color support
vim.opt.termguicolors = true

-- rounded borders for floating windows
vim.o.winborder = "rounded"

-- line numbers
vim.opt.nu = true
vim.opt.relativenumber = true
vim.o.cursorline = true

-- reserve space for gitsigns etc.
vim.opt.signcolumn = "yes"

-- hide mode, we have a status bar
vim.o.showmode = false

-- display whitespace characters
vim.o.list = true
vim.opt.listchars = { tab = "» ", trail = "·", nbsp = "␣" }

-- column marker at 80 chars
vim.opt.colorcolumn = "120"

-- disable netrw banner
vim.g.netrw_banner = 0

-- highlight yank
vim.api.nvim_create_autocmd("TextYankPost", {
	desc = "Hightlight when yanking (copying) text",
	callback = function()
		vim.hl.hl_op({ higroup = "Visual", timeout = 300 })
	end,
})

--------------------------------------------------------------------------------
-- buffers
--------------------------------------------------------------------------------

-- tab options
vim.opt.tabstop = 2
vim.opt.softtabstop = 2
vim.opt.shiftwidth = 2
vim.opt.expandtab = true

-- indentation/wrapping
vim.opt.wrap = true
vim.opt.smartindent = true

-- splits to right/bottom
vim.opt.splitright = true
vim.opt.splitbelow = true

-- keep some buffer visible while scrolling
vim.opt.scrolloff = 10

-- preview substitutions live
vim.opt.inccommand = "split"

--------------------------------------------------------------------------------
-- general behavior
--------------------------------------------------------------------------------

-- confirm on failed actions
vim.o.confirm = true

-- load per-project config from '.nvim.lua'/'.exrc' in the cwd; nvim prompts to
-- ':trust' the file, and the trust is keyed to the file's contents
vim.o.exrc = true

-- case sensitivity options
vim.opt.ignorecase = true
vim.opt.smartcase = true

-- spellcheck
-- TODO: this is kinda bad, should try find some decent plugin for it
vim.o.spell = true
vim.o.spelllang = "en_us"

-- swap/backup
vim.opt.swapfile = true
vim.opt.backup = false

-- undo options
vim.opt.undofile = true

-- enable use of system clipboard
-- schedule as this can increase startup time
vim.schedule(function()
	vim.opt.clipboard:append("unnamedplus")
end)

-- allow '@' characters in file names
vim.opt.isfname:append("@-@")

-- autocompletion
-- NOTE: completion is owned by blink.cmp (see 'blink-cmp-config.lua'). These are
-- the *built-in* completion's switches: on nvim 0.12 'autocomplete' defaults to
-- false and 'completeopt' to "menu,popup". Left enabled, they run a second
-- engine alongside blink. Commented out 2026-10-07 rather than removed - re-enable
-- if blink is ever dropped.
-- vim.o.autocomplete = true
-- vim.opt.completeopt = "menuone,noselect,fuzzy"
-- vim.opt.complete:prepend("o")
-- vim.o.pumheight = 15
-- vim.o.pummaxwidth = 120
-- vim.o.pumborder = "rounded"

-- disable autocompletion in Telescope buffer
vim.api.nvim_create_autocmd("FileType", {
	desc = "Disables autocompletion in Telescope buffers",
	pattern = "TelescopePrompt",
	callback = function()
		vim.opt_local.autocomplete = false
	end,
})

-- mdx file support
vim.filetype.add({
	extension = {
		mdx = "mdx",
	},
})

--------------------------------------------------------------------------------
-- windows
--------------------------------------------------------------------------------
if vim.fn.has("win32") == 1 then
	-- PowerShell 7 installed as an MSIX app exposes pwsh.exe in WindowsApps as a
	-- 0-byte app execution alias, which nvim's executable() check rejects, and
	-- the real package path contains spaces (which 'shell' cannot spawn).
	-- '~/.local/pwsh7' is a junction to the MSIX package directory that gives a
	-- space-free, spawnable path.
	local pwsh = vim.fn.exepath("pwsh")
	if pwsh == "" then
		local candidate = vim.fn.expand("~/.local/pwsh7/pwsh.exe")
		if vim.fn.executable(candidate) == 1 then
			pwsh = candidate
		end
	end

	if pwsh ~= "" then
		-- use PowerShell 7 for ':!' commands and ':terminal' (see ':h shell-pwsh')
		vim.o.shell = pwsh
		vim.o.shellcmdflag = "-NoLogo -NoProfile -ExecutionPolicy RemoteSigned -Command "
			.. "[Console]::InputEncoding=[Console]::OutputEncoding=[System.Text.UTF8Encoding]::new();"
			.. "$PSDefaultParameterValues['Out-File:Encoding']='utf8';"
			.. "$PSStyle.OutputRendering = 'PlainText';"
		vim.o.shellpipe = "> %s 2>&1"
		vim.o.shellquote = ""
		vim.o.shellxquote = ""
		vim.env.__SuppressAnsiEscapeSequences = "1"
	end
end
