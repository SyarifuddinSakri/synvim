vim.g.mapleader = " "
vim.g.maplocalleader = " "
vim.opt.diffopt:append("context:99999")
require("config.keymaps")
require("config.setting")
require("config.lsp")
require("config.git")
require("config.bookmark")
require("lsp.clangd")
