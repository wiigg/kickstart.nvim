-- Terminal colours from Rex's Neon Arcade and Merino Light themes.
local palettes = {
  dark = {
    bg = '#0d0d15',
    fg = '#d8dcf0',
    surface = '#1d1d25',
    border = '#2d2e39',
    muted = '#818393',
    emphasis = '#f0f2ff',
    cursor = { fg = '#0d0d15', bg = '#ff4fd8' },
    selection = { fg = '#f0f2ff', bg = '#2c2c4a' },
    ansi = {
      [0] = '#1a1a28',
      '#ff5370',
      '#3ddc97',
      '#ffd166',
      '#4f9cff',
      '#c774ff',
      '#2fd6e0',
      '#b8bcd8',
      '#5c5e78',
      '#ff7a92',
      '#6ceeb4',
      '#ffe08a',
      '#7cb6ff',
      '#da9bff',
      '#63e6ee',
      '#f0f2ff',
    },
  },
  light = {
    bg = '#ffffff',
    fg = '#1f2328',
    surface = '#f6f7f9',
    border = '#e7e9eb',
    muted = '#696d71',
    emphasis = '#24292f',
    cursor = { fg = '#b6d8ff', bg = '#0969da' },
    selection = { fg = '#ffffff', bg = '#1f2328' },
    ansi = {
      [0] = '#24292f',
      '#cf222e',
      '#116329',
      '#9d5c00',
      '#0969da',
      '#8250df',
      '#1b7c83',
      '#6e7781',
      '#57606a',
      '#a40e26',
      '#1a7f37',
      '#c47a00',
      '#218bff',
      '#a475f9',
      '#3192aa',
      '#8c959f',
    },
  },
}

local p = palettes[vim.o.background]
local ansi = p.ansi
require('mini.base16').setup {
  palette = {
    base00 = p.bg,
    base01 = p.surface,
    base02 = p.border,
    base03 = p.muted,
    base04 = ansi[7],
    base05 = p.fg,
    base06 = p.fg,
    base07 = p.emphasis,
    base08 = ansi[1],
    base09 = ansi[9],
    base0A = ansi[3],
    base0B = ansi[2],
    base0C = ansi[6],
    base0D = ansi[4],
    base0E = ansi[5],
    base0F = ansi[13],
  },
}

vim.api.nvim_set_hl(0, 'Cursor', p.cursor)
vim.api.nvim_set_hl(0, 'Visual', p.selection)
vim.api.nvim_set_hl(0, 'MiniStatuslineModeNormal', { fg = p.bg, bg = p.cursor.bg, bold = true })

-- mini.base16 derives terminal colours from syntax colours. Restore Rex's ANSI slots.
for i = 0, 15 do
  vim.g['terminal_color_' .. i] = ansi[i]
end
vim.g.colors_name = 'rex'
