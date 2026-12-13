-- Mask secrets (keys, tokens, passwords) wherever nvim draws text, including floats.
-- Ephemeral extmarks overlay one '*' per secret character at redraw time, so buffer text
-- stays real and yank/edit still work. Toggle with <leader>us.
local ns = vim.api.nvim_create_namespace 'secrets-conceal'
local enabled = true

local patterns = {
  -- `KEY = value`, `"password": 'value'`; masks only the value.
  [[\c\%(key\|secret\|token\|passw\%(or\)\?d\|pwd\|auth\|credential\|private\|access\|session\|bearer\)[A-Za-z0-9_.-]*["']\?\s*[:=]\s*["']\?\zs[^"', ;}\t]\+]],
  -- Well-known token prefixes (GitHub, Stripe/OpenAI-style, AWS, Slack, GitLab, Google, ...).
  [[\%(ghp_\|gho_\|ghu_\|ghs_\|ghr_\|github_pat_\|sk-\|sk_live_\|pk_live_\|rk_live_\|AKIA\|ASIA\|xox[bpas]-\|glpat-\|AIza\|hf_\|npm_\|dop_v1_\|shp\%(at\|ss\)_\|SG\.\|ya29\.\)[A-Za-z0-9_\-.]\{8,}]],
  -- JSON Web Tokens.
  [[eyJ[A-Za-z0-9_-]\{4,}\.[A-Za-z0-9_-]\{8,}\.[A-Za-z0-9_-]\{8,}]],
}

local function find_spans(line)
  local spans = {}
  for _, pat in ipairs(patterns) do
    local idx = 0
    while true do
      local m = vim.fn.matchstrpos(line, pat, idx)
      local s, e = m[2], m[3]
      if s < 0 then
        break
      end
      if e > s then
        spans[#spans + 1] = { s, e }
      end
      idx = math.max(e, s + 1)
    end
  end
  return spans
end

vim.api.nvim_set_decoration_provider(ns, {
  on_win = function(_, _, buf, topline, botline)
    if not enabled then
      return false
    end
    for row = topline, math.min(botline, vim.api.nvim_buf_line_count(buf) - 1) do
      local line = vim.api.nvim_buf_get_lines(buf, row, row + 1, false)[1] or ''
      for _, sp in ipairs(find_spans(line)) do
        vim.api.nvim_buf_set_extmark(buf, ns, row, sp[1], {
          end_col = sp[2],
          virt_text = { { string.rep('*', vim.fn.strchars(line:sub(sp[1] + 1, sp[2]))), 'Normal' } },
          virt_text_pos = 'overlay',
          hl_mode = 'replace',
          priority = 200,
          ephemeral = true,
        })
      end
    end
  end,
})

vim.keymap.set('n', '<leader>us', function()
  enabled = not enabled
  vim.cmd.redraw { bang = true }
  vim.notify(enabled and 'Secrets masked' or 'Secrets visible')
end, { desc = 'Toggle secret masking' })
