local treesitter = require("nvim-treesitter")

local ensure_installed = {
	-- languages
	"cpp",
	"json",
	"toml",
	"xml",
	"yaml",
	"html",
	"css",
	"bash",
	"rust",
	"astro",
	"typescript",
	"tsx",
	"markdown",
	"markdown_inline",
	"cmake",
	-- extras
	"http",
}

treesitter.install(ensure_installed)

vim.treesitter.language.register('markdown', 'mdx')

-- setup proper syntax highlighting via treesitter
vim.api.nvim_create_autocmd("FileType", {
	pattern = "*",
	callback = function(args)
		local buf = args.buf
		local ft = vim.bo[buf].filetype
		local lang = vim.treesitter.language.get_lang(ft)

		if not lang then
			return
		end

		local ok_add = pcall(vim.treesitter.language.add, lang)

		if not ok_add then
			return
		end

		pcall(vim.treesitter.start, buf, lang)
	end,
})
