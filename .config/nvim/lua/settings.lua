-- =========================
-- Mason
-- =========================
require('mason').setup({
ui = {
icons = {
package_installed = "✓",
package_pending = "➜",
package_uninstalled = "✗"
}
}
})

-- =========================
-- Lualine
-- =========================
require('lualine').setup {
options = {
icons_enabled = true,
theme = 'iceberg_dark',
component_separators = { left = '', right = ''},
section_separators = { left = '', right = ''},
always_divide_middle = true,
always_show_tabline = true,
},
}

-- =========================
-- Mason LSP
-- =========================
require('mason-lspconfig').setup({
ensure_installed = { 'pylsp', 'lua_ls', 'rust_analyzer' },
})

-- =========================
-- Highlight Colors
-- =========================
require("nvim-highlight-colors").setup {
render = 'background',
virtual_symbol = '',
}

-- =========================
-- LSP CONFIG (Neovim 0.11+)
-- =========================

-- on_attach compartilhado
local on_attach = function(_, bufnr)
local bufopts = { noremap = true, silent = true, buffer = bufnr }

vim.api.nvim_buf_set_option(bufnr, 'omnifunc', 'v:lua.vim.lsp.omnifunc')

vim.keymap.set('n', 'gD', vim.lsp.buf.declaration, bufopts)
vim.keymap.set('n', 'gd', vim.lsp.buf.definition, bufopts)
vim.keymap.set('n', 'gr', vim.lsp.buf.references, bufopts)
vim.keymap.set('n', 'K', vim.lsp.buf.hover, bufopts)
vim.keymap.set('n', 'gi', vim.lsp.buf.implementation, bufopts)
vim.keymap.set('n', '<C-k>', vim.lsp.buf.signature_help, bufopts)
vim.keymap.set('n', '<space>rn', vim.lsp.buf.rename, bufopts)
vim.keymap.set('n', '<space>ca', vim.lsp.buf.code_action, bufopts)

vim.keymap.set('n', '<space>f', function()
    vim.lsp.buf.format({ async = true })
end, bufopts)

end

-- Python (pylsp)
vim.lsp.config.pylsp = {
on_attach = on_attach,
settings = {
pylsp = {
plugins = {
pycodestyle = {
ignore = {
'E305','E302','W291','E265','E203','E501','E241','W293',
'W292','E401','E231','E303','E202','E201','E741','E128','E226'
},
maxLineLength = 100,
},
},
},
},
}

-- Lua
vim.lsp.config.lua_ls = {
on_attach = on_attach,
settings = {
Lua = {
diagnostics = { globals = { 'vim' } },
telemetry = { enable = false },
},
},
}

-- Rust
vim.lsp.config.rust_analyzer = {
on_attach = on_attach,
}

-- Ativa os servidores
vim.lsp.enable({
'pylsp',
'lua_ls',
'rust_analyzer',
})

