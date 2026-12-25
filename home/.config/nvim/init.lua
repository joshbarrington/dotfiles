require 'settings'
require 'keymaps'

-- Fix for blink.cmp index field '*' nil error in Neovim 0.11+
if vim.fn.has('nvim-0.11') == 1 then
  vim.lsp.config('*', { capabilities = {} })
end

local lazypath = vim.fn.stdpath 'data' .. '/lazy/lazy.nvim'
if not vim.loop.fs_stat(lazypath) then
  vim.fn.system {
    'git',
    'clone',
    '--filter=blob:none',
    'https://github.com/folke/lazy.nvim.git',
    '--branch=stable',
    lazypath,
  }
end
vim.opt.rtp:prepend(lazypath)

require('lazy').setup({
  'tpope/vim-fugitive',
  'tpope/vim-rhubarb',
  'tpope/vim-sleuth',
  'shumphrey/fugitive-gitlab.vim',
  'mg979/vim-visual-multi',
  {
    'JezerM/oil-lsp-diagnostics.nvim',
    opts = {},
  },
  { 'lukas-reineke/indent-blankline.nvim', main = 'ibl', opts = {} },
  { 'numToStr/Comment.nvim', opts = {} },
  { import = 'plugins' },
}, {})

-- Remove trailing whitespace on write
vim.api.nvim_create_autocmd('BufWritePre', { command = '%s/\\s\\+$//e' })

local highlight_group = vim.api.nvim_create_augroup('YankHighlight', { clear = true })
vim.api.nvim_create_autocmd('TextYankPost', {
  callback = function()
    vim.highlight.on_yank()
  end,
  group = highlight_group,
  pattern = '*',
})

-- Treesitter: needs the tree-sitter CLI and a C compiler to build parsers
local treesitter = require 'nvim-treesitter'
treesitter.install { 'go', 'lua', 'python', 'rust', 'tsx', 'typescript', 'markdown', 'yaml', 'toml', 'gomod' }

local function start_treesitter(buf, lang)
  if vim.api.nvim_buf_is_valid(buf) and pcall(vim.treesitter.start, buf, lang) then
    vim.bo[buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
  end
end

vim.api.nvim_create_autocmd('FileType', {
  group = vim.api.nvim_create_augroup('TreesitterStart', { clear = true }),
  callback = function(args)
    local lang = vim.treesitter.language.get_lang(args.match)
    if not lang then
      return
    end
    if vim.treesitter.language.add(lang) then
      start_treesitter(args.buf, lang)
    elseif vim.list_contains(treesitter.get_available(), lang) then
      -- install missing parsers the first time a filetype is opened
      treesitter.install(lang):await(vim.schedule_wrap(function()
        start_treesitter(args.buf, lang)
      end))
    end
  end,
})

-- Creates a user command named :RestartBlinkCmp
vim.api.nvim_create_user_command('RestartBlinkCmp', function()
  package.loaded['blink.cmp'] = nil
  require 'blink.cmp'
  print 'Successfully restarted blink.cmp'
end, {
  desc = 'Restarts the blink.cmp module',
})
