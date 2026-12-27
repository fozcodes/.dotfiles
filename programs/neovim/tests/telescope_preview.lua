-- Run from the repository root: nvim --headless -i NONE -c 'luafile programs/neovim/tests/telescope_preview.lua' -c 'qa!'
vim.o.columns = 160
vim.o.lines = 50
require("lazy").load { plugins = { "telescope.nvim" } }
require("telescope.builtin").find_files { cwd = vim.fn.getcwd(), find_command = { "printf", "README.md\n" } }

local prompt = vim.api.nvim_get_current_buf()
local picker = require("telescope.actions.state").get_current_picker(prompt)
assert(vim.wait(5000, function()
  return picker.previewer.state
    and picker.previewer.state.bufnr
    and vim.treesitter.highlighter.active[picker.previewer.state.bufnr]
end, 50), "Preview highlighting did not start")

local buffer = picker.previewer.state.bufnr
vim.treesitter.get_parser(buffer, "markdown"):parse(true)
local messages = vim.api.nvim_exec2("messages", { output = true }).output
assert(not messages:find("ft_to_lang", 1, true), messages)
require("telescope.actions").select_default(prompt)
assert(vim.wait(1000, function()
  return vim.api.nvim_buf_get_name(0) == vim.fn.fnamemodify("README.md", ":p")
end), "File finder did not open the selected file")
print "Telescope file finder preview and selection passed"
