-- Run from the repository root: nvim --headless -i NONE -c 'luafile programs/neovim/tests/treesitter.lua' -c 'qa!'
local buffer = vim.api.nvim_get_current_buf()
vim.api.nvim_buf_set_lines(buffer, 0, -1, false, { "# Example", "", "```lua", "print(1)", "```" })
vim.bo[buffer].filetype = "markdown"

local parser = vim.treesitter.get_parser(buffer, "markdown")
parser:parse(true)
assert(vim.treesitter.highlighter.active[buffer], "Markdown highlighting did not start")
assert(parser:children().lua, "The fenced Lua block was not parsed as Lua")
assert(parser:children().markdown_inline, "Inline Markdown was not parsed")

vim.wait(500)
local messages = vim.api.nvim_exec2("messages", { output = true }).output
assert(not messages:find("attempt to call method 'range'", 1, true), messages)
assert(not messages:find("Tree-sitter could not start", 1, true), messages)

local treesitter = require "nvim-treesitter"
local original_add = vim.treesitter.language.add
local original_available = treesitter.get_available
local original_install = treesitter.install
local requested
vim.treesitter.language.add = function()
  return nil, "parser not found"
end
treesitter.get_available = function()
  return { "treesitter_test_language" }
end
treesitter.install = function(languages)
  requested = languages[1]
  return { await = function() end }
end
local other = vim.api.nvim_create_buf(false, true)
vim.bo[other].filetype = "treesitter_test_language"
assert(requested == "treesitter_test_language", "Missing parser was not installed")
vim.treesitter.language.add = original_add
treesitter.get_available = original_available
treesitter.install = original_install
print "Tree-sitter Markdown parsing and automatic installation passed"
