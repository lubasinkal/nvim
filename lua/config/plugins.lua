-- vim.pack setup (nvim 0.12)

-- hooks must be before first vim.pack.add (:h PackChanged)
vim.api.nvim_create_autocmd('PackChanged', {
  group = vim.api.nvim_create_augroup('PackHooks', { clear = true }),
  callback = function(ev)
    local data = ev.data or {}
    local name = data.spec and data.spec.name or ''
    local src = data.spec and data.spec.src or ''
    local kind = data.kind or ''
    local is_install = kind == 'install' or kind == 'update'
    if is_install and (name:match 'treesitter' or src:match 'treesitter') then
      pcall(function()
        if not data.active then
          vim.cmd.packadd 'nvim-treesitter'
        end
        vim.cmd.TSUpdate()
      end)
    end
  end,
})

-- ui (plenary + nui get added next to neo-tree, their only consumer)
vim.pack.add { 'https://github.com/scottmckendry/cyberdream.nvim' }
require('cyberdream').setup { transparent = true, italic_comments = true, terminal_colors = true }
vim.cmd 'colorscheme cyberdream'

vim.pack.add { 'https://github.com/echasnovski/mini.nvim' }
require('mini.comment').setup()
require('mini.icons').setup()
require('mini.notify').setup { lsp_progress = { enable = false } }
require('mini.indentscope').setup()
require('mini.pairs').setup()
require('mini.ai').setup()
require('mini.surround').setup {
  mappings = {
    add = 'gsa', -- Add surrounding in Normal and Visual modes
    delete = 'gsd', -- Delete surrounding
    find = 'gsf', -- Find surrounding (to the right)
    find_left = 'gsF', -- Find surrounding (to the left)
    highlight = 'gsh', -- Highlight surrounding
    replace = 'gsr', -- Replace surrounding
    update_n_lines = 'gsn', -- Update `n_lines`
  },
}
local statusline = require 'mini.statusline'
statusline.setup { use_icons = vim.g.have_nerd_font }
---@diagnostic disable-next-line: duplicate-set-field
statusline.section_location = function()
  return '%2l:%-2v'
end
require('mini.tabline').setup()

vim.pack.add { 'https://github.com/folke/which-key.nvim' }
require('which-key').setup {
  preset = 'helix',
  icons = { mappings = vim.g.have_nerd_font, keys = {} },
  spec = {
    { '<leader>b', group = 'Buffer', icon = { icon = '󰈔 ', color = 'cyan' } },
    { '<leader>s', group = 'Search', icon = { icon = ' ', color = 'green' } },
    { '<leader>g', group = 'Git', icon = { icon = '󰊢', color = 'orange' } },
    { '<leader>u', group = 'UI / Toggles', icon = { icon = '󰙵 ', color = 'cyan' } },
    { '<leader>w', group = 'Sessions', icon = { icon = '󰉋 ', color = 'azure' } },
    { '<leader>t', group = 'Terminal', icon = { icon = ' ', color = 'red' } },
    { '<leader>e', group = 'Explorer', icon = { icon = '󰉋 ', color = 'blue' } },
    { '<leader>r', group = 'Restart', icon = { icon = '󰜉 ', color = 'purple' } },
    { '<leader>q', group = 'Quickfix', icon = { icon = '󰅚 ', color = 'orange' } },
    { '<leader>h', group = 'Git [H]unk', mode = { 'n', 'v' }, icon = { icon = '󰊢', color = 'orange' } },
    { '<leader>p', group = 'Pack', icon = { icon = '󰏗 ', color = 'blue' } },
    { 'gs', group = 'Surround', mode = { 'n', 'x' }, icon = { icon = '󰕘', color = 'yellow' } },
    { 'gr', group = 'LSP Actions', mode = { 'n' }, icon = { icon = '󱧡 ', color = 'orange' } },
  },
}

-- files
vim.pack.add { 'https://github.com/stevearc/oil.nvim' } -- no lazy-load per README
require('oil').setup { lsp_file_methods = { enabled = false }, view_options = { show_hidden = true } }
vim.keymap.set('n', '-', '<CMD>Oil<CR>', { desc = 'Open Oil (parent directory)' })

vim.pack.add {
  { src = 'https://github.com/nvim-neo-tree/neo-tree.nvim', version = vim.version.range '3' },
  'https://github.com/nvim-lua/plenary.nvim',
  'https://github.com/MunifTanjim/nui.nvim',
}
require('neo-tree').setup { window = { position = 'right', width = 25 } }

-- search
vim.pack.add { 'https://github.com/ibhagwan/fzf-lua' }
local fzf = require 'fzf-lua'
fzf.setup {
  winopts = { preview = { layout = 'horizontal', horizontal = 'right:55%' } },
  keymap = {
    fzf = { ['ctrl-j'] = 'down', ['ctrl-k'] = 'up', ['ctrl-q'] = 'select-all+accept' },
    builtin = { ['ctrl-c'] = 'close', ['ctrl-x'] = 'jump-accept', ['ctrl-v'] = 'jump', ['ctrl-t'] = 'jump-tab' },
  },
  buffers = { sort_lastused = true, previewer = false, winopts = { height = 0.4, width = 0.6, row = 0.4 } },
  oldfiles = { include_current_session = true },
  files = {
    fd_opts = "--color=never --type f --type l --hidden --follow --exclude .git --exclude node_modules",
    rg_opts = "--color=never --files --hidden --follow -g '!{.git,node_modules}/*'",
  },
  grep = {
    rg_opts = "--column --line-number --no-heading --color=always --smart-case --hidden -g '!{.git,node_modules}/*'",
  },
  lsp = { async_or_timeout = 5000, symbols = { symbol_style = 1 } },
}
fzf.register_ui_select()

vim.pack.add { 'https://github.com/folke/flash.nvim' }
require('flash').setup()
vim.keymap.set({ 'n', 'x', 'o' }, 's', function()
  require('flash').jump()
end, { desc = 'Flash' })
vim.keymap.set({ 'n', 'x', 'o' }, 'S', function()
  require('flash').treesitter()
end, { desc = 'Flash Treesitter' })
vim.keymap.set('o', 'r', function()
  require('flash').remote()
end, { desc = 'Remote Flash' })
vim.keymap.set({ 'o', 'x' }, 'R', function()
  require('flash').treesitter_search()
end, { desc = 'Treesitter Search' })
vim.keymap.set('c', '<c-s>', function()
  require('flash').toggle()
end, { desc = 'Toggle Flash Search' })

vim.pack.add { { src = 'https://github.com/nvim-treesitter/nvim-treesitter', version = 'main' } } -- main=0.12 rewrite, master=0.11 legacy
-- treesitter — main rewrite: enable per filetype, fetch parser on demand
-- (no parser registered → none runs, and the filetype is downloaded async)
vim.api.nvim_create_autocmd('FileType', {
  group = vim.api.nvim_create_augroup('TreesitterEnable', { clear = true }),
  callback = function(ev)
    local ok, lang = pcall(vim.treesitter.language.get_lang, ev.match)
    if ok and lang then
      if pcall(vim.treesitter.language.add, lang) then
        pcall(vim.treesitter.start, ev.buf)
        vim.bo[ev.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
      elseif vim.fn.executable 'tree-sitter' == 1 then -- builds need the CLI; without it legacy syntax covers the gap
        require('nvim-treesitter').install { lang } -- highlights start on the next open
      end
    end
  end,
})

-- treesitter textobjects (af/if, ac/ic, aa/ia) and sticky context header
vim.pack.add { { src = 'https://github.com/nvim-treesitter/nvim-treesitter-textobjects', version = 'main' } }
require('nvim-treesitter-textobjects').setup { select = { lookahead = true } }
local function tso_select(query)
  return function()
    require('nvim-treesitter-textobjects.select').select_textobject(query, 'textobjects')
  end
end
for key, query in pairs {
  af = '@function.outer',
  ['if'] = '@function.inner',
  ac = '@class.outer',
  ic = '@class.inner',
  aa = '@parameter.outer',
  ia = '@parameter.inner',
} do
  vim.keymap.set({ 'x', 'o' }, key, tso_select(query), { desc = 'Textobject ' .. query })
end

vim.pack.add { 'https://github.com/nvim-treesitter/nvim-treesitter-context' }
require('treesitter-context').setup { max_lines = 3 }

-- git
vim.pack.add { 'https://github.com/lewis6991/gitsigns.nvim' }
require('gitsigns').setup {
  current_line_blame = true,
  current_line_blame_formatter = '<author>, <author_time:%R> - <summary>',
  on_attach = function(bufnr)
    local gs = require 'gitsigns'
    local function map(mode, l, r, opts)
      opts = opts or {}
      opts.buffer = bufnr
      vim.keymap.set(mode, l, r, opts)
    end
    map('n', ']c', function()
      if vim.wo.diff then
        vim.cmd.normal { ']c', bang = true }
      else
        gs.nav_hunk 'next'
      end
    end, { desc = 'Next Hunk' })
    map('n', '[c', function()
      if vim.wo.diff then
        vim.cmd.normal { '[c', bang = true }
      else
        gs.nav_hunk 'prev'
      end
    end, { desc = 'Prev Hunk' })
    map('n', '<leader>hs', gs.stage_hunk, { desc = 'Stage Hunk' })
    map('n', '<leader>hr', gs.reset_hunk, { desc = 'Reset Hunk' })
    map('v', '<leader>hs', function()
      gs.stage_hunk { vim.fn.line '.', vim.fn.line 'v' }
    end, { desc = 'Stage Hunk' })
    map('v', '<leader>hr', function()
      gs.reset_hunk { vim.fn.line '.', vim.fn.line 'v' }
    end, { desc = 'Reset Hunk' })
    map('n', '<leader>hp', gs.preview_hunk, { desc = 'Preview Hunk' })
    map('n', '<leader>hb', function()
      gs.blame_line { full = true }
    end, { desc = 'Blame line' })
    map('n', '<leader>tb', gs.toggle_current_line_blame, { desc = 'Toggle blame' })
  end,
}

-- notes
vim.pack.add { 'https://github.com/MeanderingProgrammer/render-markdown.nvim' }
require('render-markdown').setup { html = { enabled = false }, latex = { enabled = false } }

vim.pack.add {
  'https://github.com/lubasinkal/marko.nvim',
}

require('marko').setup {}

-- built-in
vim.cmd.packadd 'nvim.undotree'

-- pack keymaps
vim.keymap.set('n', '<leader>pu', function()
  vim.pack.update()
end, { desc = 'Update plugins' })
vim.keymap.set('n', '<leader>pU', function()
  vim.pack.update(nil, { force = true })
end, { desc = 'Update plugins (force)' })
vim.keymap.set('n', '<leader>pl', function()
  local lines = {}
  for _, p in ipairs(vim.pack.get()) do
    lines[#lines + 1] = string.format('%s %s', p.active and '✓' or ' ', p.spec and p.spec.name or '?')
  end
  table.sort(lines)
  vim.notify('Installed plugins:\n' .. table.concat(lines, '\n'))
end, { desc = 'List plugins' })
