-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua

local map = LazyVim.safe_keymap_set

-- keep the cursor centered on big jumps
map("n", "G", "Gzz", { desc = "Go to bottom of the file" })
map("n", "}", "}zz", { desc = "Jump paragraph" })
map("n", "{", "{zz", { desc = "Jump paragraph" })

map("n", "<leader>db", "_v$%$y$%o<Esc>o<Esc>p", { desc = "Duplicate block" })

-- note: in most terminals <Tab> is the same key as <C-i> (jump forward)
map("n", "<Tab>", ">>", { desc = "Indent line" })
map("n", "<S-Tab>", "<<", { desc = "Dedent line" })
