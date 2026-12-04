-- rest.nvim declares its dependencies as luarocks, which vim.pack can't install,
-- so they are pulled as plain git plugins instead.
vim.pack.add({
	{ src = "https://github.com/nvim-neotest/nvim-nio" },
	{ src = "https://github.com/j-hui/fidget.nvim" },
	{ src = "https://github.com/manoelcampos/xml2lua" },
	{ src = "https://github.com/lunarmodules/lua-mimetypes" },
	{ src = "https://github.com/rest-nvim/rest.nvim" },
})

-- xml2lua and lua-mimetypes keep their modules at the repo root instead of
-- lua/, so they are not reachable through 'runtimepath'.
local opt = vim.fn.stdpath("data") .. "/site/pack/core/opt/"
for _, name in ipairs({ "xml2lua", "lua-mimetypes" }) do
	package.path = opt .. name .. "/?.lua;" .. package.path
end

local keymap = vim.keymap.set

keymap("n", "<leader>rs", "<cmd>Rest run<cr>", { desc = "Send request" })
keymap("n", "<leader>rr", "<cmd>Rest last<cr>", { desc = "Replay last request" })
keymap("n", "<leader>ro", "<cmd>Rest open<cr>", { desc = "Open response pane" })
keymap("n", "<leader>re", "<cmd>Rest env select<cr>", { desc = "Select env file" })
keymap("n", "<leader>rc", "<cmd>Rest curl yank<cr>", { desc = "Copy request as curl" })
