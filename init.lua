vim.g.mapleader = ' '
vim.g.maplocalleader = ' '
vim.g.have_nerd_font = true

vim.o.number = true
vim.o.relativenumber = true
vim.o.mouse = 'a'
vim.o.showmode = false

-- Defer clipboard provider detection until after startup.
vim.schedule(function() vim.o.clipboard = 'unnamedplus' end)

vim.o.breakindent = true
vim.o.undofile = true

-- mini.files handles directory buffers.
vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1

vim.o.ignorecase = true
vim.o.smartcase = true
vim.o.signcolumn = 'yes'
vim.o.updatetime = 250
vim.o.timeoutlen = 300
vim.o.splitright = true
vim.o.splitbelow = true
vim.o.list = true
vim.opt.listchars = { tab = '» ', trail = '·', nbsp = '␣' }
vim.o.inccommand = 'split'
vim.o.cursorline = true
vim.o.scrolloff = 10
vim.o.confirm = true

vim.keymap.set('n', '<Esc>', '<cmd>nohlsearch<CR>')

vim.diagnostic.config {
  update_in_insert = false,
  severity_sort = true,
  float = { border = 'rounded', source = 'if_many' },
  underline = { severity = { min = vim.diagnostic.severity.WARN } },
  virtual_text = true,
  virtual_lines = false,
  jump = {
    on_jump = function(_, bufnr)
      vim.diagnostic.open_float {
        bufnr = bufnr,
        scope = 'cursor',
        focus = false,
      }
    end,
  },
}

vim.keymap.set('n', '<leader>q', vim.diagnostic.setloclist, { desc = 'Open diagnostic location list' })
vim.keymap.set('t', '<Esc><Esc>', '<C-\\><C-n>', { desc = 'Exit terminal mode' })

vim.api.nvim_create_autocmd('TextYankPost', {
  desc = 'Highlight when yanking (copying) text',
  group = vim.api.nvim_create_augroup('kickstart-highlight-yank', { clear = true }),
  callback = function() vim.hl.hl_op() end,
})

local lazy_root = vim.fn.stdpath 'data' .. '/lazy'
local lazypath = lazy_root .. '/lazy.nvim'
if not vim.uv.fs_stat(lazypath) then
  local lazyrepo = 'https://github.com/folke/lazy.nvim.git'
  local out = vim.fn.system { 'git', 'clone', '--filter=blob:none', '--branch=stable', lazyrepo, lazypath }
  if vim.v.shell_error ~= 0 then error('Error cloning lazy.nvim:\n' .. out) end
end

---@type vim.Option
local rtp = vim.opt.rtp
rtp:prepend(lazypath)

require('lazy').setup({
  { 'NMAC427/guess-indent.nvim', opts = {} },

  {
    'lewis6991/gitsigns.nvim',
    ---@module 'gitsigns'
    ---@type Gitsigns.Config
    ---@diagnostic disable-next-line: missing-fields
    opts = {
      signs = {
        add = { text = '+' }, ---@diagnostic disable-line: missing-fields
        change = { text = '~' }, ---@diagnostic disable-line: missing-fields
        delete = { text = '_' }, ---@diagnostic disable-line: missing-fields
        topdelete = { text = '‾' }, ---@diagnostic disable-line: missing-fields
        changedelete = { text = '~' }, ---@diagnostic disable-line: missing-fields
      },
      on_attach = function(bufnr)
        local gitsigns = require 'gitsigns'
        for key, direction in pairs { [']c'] = 'next', ['[c'] = 'prev' } do
          vim.keymap.set('n', key, function()
            if vim.wo.diff then
              vim.cmd.normal { vim.v.count1 .. key, bang = true }
            else
              gitsigns.nav_hunk(direction)
            end
          end, { buf = bufnr, desc = 'Go to ' .. direction .. ' Git hunk' })
        end
        vim.keymap.set('n', '<leader>hp', gitsigns.preview_hunk, { buf = bufnr, desc = 'Preview Git hunk' })
      end,
    },
  },

  {
    'folke/which-key.nvim',
    event = 'VimEnter',
    ---@module 'which-key'
    ---@type wk.Opts
    ---@diagnostic disable-next-line: missing-fields
    opts = {
      delay = 0,
      icons = { mappings = vim.g.have_nerd_font },

      spec = {
        { '<leader>s', group = '[S]earch', mode = { 'n', 'v' } },
        { '<leader>t', group = '[T]oggle' },
        { '<leader>h', group = 'Git [H]unk' },
        { 'gr', group = 'LSP Actions', mode = { 'n' } },
      },
    },
  },

  {
    'nvim-telescope/telescope.nvim',
    enabled = true,
    event = 'VimEnter',
    dependencies = {
      'nvim-lua/plenary.nvim',
      {
        'nvim-telescope/telescope-fzf-native.nvim',
        build = 'make',
        cond = function() return vim.fn.executable 'make' == 1 end,
      },
      { 'nvim-telescope/telescope-ui-select.nvim' },
      { 'nvim-tree/nvim-web-devicons', enabled = vim.g.have_nerd_font },
    },
    config = function()
      require('telescope').setup {
        pickers = {
          find_files = { find_command = { 'rg', '--files', '--hidden', '--glob', '!.git' } },
          live_grep = { additional_args = { '--hidden', '--glob', '!.git' } },
          grep_string = { additional_args = { '--hidden', '--glob', '!.git' } },
        },
        extensions = {
          ['ui-select'] = { require('telescope.themes').get_dropdown() },
        },
      }

      pcall(require('telescope').load_extension, 'fzf')
      pcall(require('telescope').load_extension, 'ui-select')

      local builtin = require 'telescope.builtin'
      vim.keymap.set('n', '<leader>sh', builtin.help_tags, { desc = '[S]earch [H]elp' })
      vim.keymap.set('n', '<leader>sk', builtin.keymaps, { desc = '[S]earch [K]eymaps' })
      vim.keymap.set('n', '<leader>sf', builtin.find_files, { desc = '[S]earch [F]iles' })
      vim.keymap.set('n', '<leader>ss', builtin.builtin, { desc = '[S]earch [S]elect Telescope' })
      vim.keymap.set({ 'n', 'v' }, '<leader>sw', builtin.grep_string, { desc = '[S]earch current [W]ord' })
      vim.keymap.set('n', '<leader>sg', builtin.live_grep, { desc = '[S]earch by [G]rep' })
      vim.keymap.set('n', '<leader>sd', builtin.diagnostics, { desc = '[S]earch [D]iagnostics' })
      vim.keymap.set('n', '<leader>sr', builtin.resume, { desc = '[S]earch [R]esume' })
      vim.keymap.set('n', '<leader>s.', builtin.oldfiles, { desc = '[S]earch Recent Files ("." for repeat)' })
      vim.keymap.set('n', '<leader>sc', builtin.commands, { desc = '[S]earch [C]ommands' })
      vim.keymap.set('n', '<leader><leader>', builtin.buffers, { desc = '[ ] Find existing buffers' })

      vim.api.nvim_create_autocmd('LspAttach', {
        group = vim.api.nvim_create_augroup('telescope-lsp-attach', { clear = true }),
        callback = function(event)
          local buf = event.buf

          vim.keymap.set('n', 'grr', builtin.lsp_references, { buf = buf, desc = '[G]oto [R]eferences' })
          vim.keymap.set('n', 'gri', builtin.lsp_implementations, { buf = buf, desc = '[G]oto [I]mplementation' })
          vim.keymap.set('n', 'grd', builtin.lsp_definitions, { buf = buf, desc = '[G]oto [D]efinition' })
          vim.keymap.set('n', 'gO', builtin.lsp_document_symbols, { buf = buf, desc = 'Open Document Symbols' })
          vim.keymap.set('n', 'gW', builtin.lsp_dynamic_workspace_symbols, { buf = buf, desc = 'Open Workspace Symbols' })
          vim.keymap.set('n', 'grt', builtin.lsp_type_definitions, { buf = buf, desc = '[G]oto [T]ype Definition' })
        end,
      })

      vim.keymap.set(
        'n',
        '<leader>/',
        function()
          builtin.current_buffer_fuzzy_find(require('telescope.themes').get_dropdown {
            winblend = 10,
            previewer = false,
          })
        end,
        { desc = '[/] Fuzzily search in current buffer' }
      )

      vim.keymap.set(
        'n',
        '<leader>s/',
        function()
          builtin.live_grep {
            grep_open_files = true,
            prompt_title = 'Live Grep in Open Files',
          }
        end,
        { desc = '[S]earch [/] in Open Files' }
      )

      vim.keymap.set('n', '<leader>sn', function() builtin.find_files { cwd = vim.fn.stdpath 'config' } end, { desc = '[S]earch [N]eovim files' })
    end,
  },

  {
    'neovim/nvim-lspconfig',
    dependencies = {
      -- Set up Mason before its dependents.
      {
        'mason-org/mason.nvim',
        ---@module 'mason.settings'
        ---@type MasonSettings
        ---@diagnostic disable-next-line: missing-fields
        opts = {},
      },
      -- Maps LSP server names between nvim-lspconfig and Mason package names.
      'mason-org/mason-lspconfig.nvim',
      'WhoIsSethDaniel/mason-tool-installer.nvim',
      'b0o/SchemaStore.nvim',
      'saghen/blink.cmp',
      { 'j-hui/fidget.nvim', opts = {} },
    },
    config = function()
      local highlight_method = 'textDocument/documentHighlight'
      local highlight_group = vim.api.nvim_create_augroup('kickstart-lsp-highlight', { clear = true })

      local function enable_document_highlights(buf)
        local scope = { group = highlight_group, buf = buf }
        if #vim.api.nvim_get_autocmds(scope) > 0 then return end

        vim.api.nvim_create_autocmd({ 'CursorHold', 'CursorHoldI' }, {
          group = highlight_group,
          buf = buf,
          callback = vim.lsp.buf.document_highlight,
        })
        vim.api.nvim_create_autocmd({ 'CursorMoved', 'CursorMovedI' }, {
          group = highlight_group,
          buf = buf,
          callback = vim.lsp.buf.clear_references,
        })
        vim.api.nvim_create_autocmd('LspDetach', {
          group = highlight_group,
          buf = buf,
          callback = function(event)
            -- LspDetach fires while the departing client is still attached.
            for _, client in ipairs(vim.lsp.get_clients { bufnr = buf, method = highlight_method }) do
              if client.id ~= event.data.client_id then return end
            end
            vim.lsp.util.buf_clear_references(buf)
            vim.api.nvim_clear_autocmds(scope)
          end,
        })
      end

      vim.api.nvim_create_autocmd('LspAttach', {
        group = vim.api.nvim_create_augroup('kickstart-lsp-attach', { clear = true }),
        callback = function(event)
          vim.keymap.set('n', 'grD', vim.lsp.buf.declaration, { buf = event.buf, desc = 'LSP: [G]oto [D]eclaration' })

          local client = vim.lsp.get_client_by_id(event.data.client_id)
          if client and client.name == 'ruff' then
            -- Prefer Pyright for hover while keeping Ruff for diagnostics, fixes, and formatting.
            client.server_capabilities.hoverProvider = false
          end

          if client and client:supports_method(highlight_method, event.buf) then enable_document_highlights(event.buf) end

          if client and client:supports_method('textDocument/inlayHint', event.buf) then
            vim.keymap.set('n', '<leader>th', function()
              local filter = { bufnr = event.buf }
              vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled(filter), filter)
            end, { buf = event.buf, desc = 'LSP: [T]oggle Inlay [H]ints' })
          end
        end,
      })

      ---@type table<string, vim.lsp.Config>
      local servers = {
        biome = {
          filetypes = { 'javascript', 'javascriptreact', 'typescript', 'typescriptreact' },
        },
        gopls = {
          settings = {
            gopls = {
              staticcheck = true,
              usePlaceholders = true,
            },
          },
        },
        jsonls = {
          settings = {
            json = {
              format = { enable = true },
              schemas = require('schemastore').json.schemas(),
              validate = { enable = true },
            },
          },
        },
        marksman = {},
        pyright = {
          settings = {
            python = {
              analysis = {
                typeCheckingMode = 'basic',
                diagnosticSeverityOverrides = {
                  reportUnusedImport = 'none', -- Ruff handles these
                  reportUnusedVariable = 'none',
                },
              },
            },
          },
        },
        ruff = {},
        ts_ls = {},

        lua_ls = {
          before_init = function(_, config)
            local root = config.root_dir and vim.uv.fs_realpath(config.root_dir)
            if not root or root ~= vim.uv.fs_realpath(vim.fn.stdpath 'config') then return end
            if vim.uv.fs_stat(root .. '/.luarc.json') or vim.uv.fs_stat(root .. '/.luarc.jsonc') then return end

            config.settings = vim.tbl_deep_extend('force', config.settings or {}, {
              Lua = {
                runtime = { version = 'LuaJIT', path = { 'lua/?.lua', 'lua/?/init.lua' } },
                workspace = {
                  checkThirdParty = false,
                  -- Only index plugin types referenced by this config's annotations.
                  library = {
                    vim.env.VIMRUNTIME,
                    '${3rd}/luv/library',
                    lazypath .. '/lua/lazy/types.lua',
                    lazy_root .. '/blink.cmp/lua/blink/cmp/config',
                    lazy_root .. '/conform.nvim/lua/conform/types.lua',
                    lazy_root .. '/gitsigns.nvim/lua/gitsigns/config.lua',
                    lazy_root .. '/mason.nvim/lua/mason/settings.lua',
                    lazy_root .. '/todo-comments.nvim/lua/todo-comments/config.lua',
                    lazy_root .. '/which-key.nvim/lua/which-key/config.lua',
                  },
                },
              },
            })
          end,
        },
        bashls = {},
      }

      local ensure_installed = vim.tbl_keys(servers or {})
      vim.list_extend(ensure_installed, {
        'stylua',
        'markdownlint-cli2',
        'gofumpt',
        'goimports',
      })

      require('mason-tool-installer').setup { ensure_installed = ensure_installed }

      for name, server in pairs(servers) do
        vim.lsp.config(name, server)
        vim.lsp.enable(name)
      end
    end,
  },

  {
    'stevearc/conform.nvim',
    event = { 'BufWritePre' },
    cmd = { 'ConformInfo' },
    keys = {
      {
        '<leader>f',
        function() require('conform').format { async = true, lsp_format = 'fallback' } end,
        mode = '',
        desc = '[F]ormat buffer',
      },
    },
    init = function() vim.o.formatexpr = "v:lua.require'conform'.formatexpr()" end,
    ---@module 'conform'
    ---@type conform.setupOpts
    opts = {
      notify_on_error = true,
      format_on_save = function(bufnr)
        local ft = vim.bo[bufnr].filetype
        if ft == 'c' or ft == 'cpp' then return nil end

        -- Conform sets Biome's working directory only when it finds a project config.
        local biome_filetypes = { javascript = true, javascriptreact = true, typescript = true, typescriptreact = true }
        if biome_filetypes[ft] and not require('conform').get_formatter_info('biome', bufnr).cwd then return nil end

        return { timeout_ms = 1500, lsp_format = 'fallback' }
      end,
      formatters_by_ft = {
        lua = { 'stylua' },
        javascript = { 'biome-organize-imports', 'biome' },
        javascriptreact = { 'biome-organize-imports', 'biome' },
        typescript = { 'biome-organize-imports', 'biome' },
        typescriptreact = { 'biome-organize-imports', 'biome' },
        python = { 'ruff_organize_imports', 'ruff_format' },
        go = { 'gofumpt', 'goimports' },
      },
    },
  },
  {
    'mfussenegger/nvim-lint',
    event = { 'BufReadPre', 'BufNewFile' },
    config = function()
      local lint = require 'lint'

      lint.linters_by_ft = {
        markdown = { 'markdownlint-cli2' },
      }
      -- Project globs combined with automatic fixes can rewrite files outside this buffer.
      lint.linters['markdownlint-cli2'].args = { '--no-globs', '-' }

      local markdown_configs = {
        '.markdownlint-cli2.jsonc',
        '.markdownlint-cli2.yaml',
        '.markdownlint-cli2.cjs',
        '.markdownlint-cli2.mjs',
        '.markdownlint.jsonc',
        '.markdownlint.json',
        '.markdownlint.yaml',
        '.markdownlint.yml',
        '.markdownlint.cjs',
        '.markdownlint.mjs',
      }

      local lint_augroup = vim.api.nvim_create_augroup('kickstart-lint', { clear = true })
      vim.api.nvim_create_autocmd({ 'BufEnter', 'BufWritePost', 'InsertLeave' }, {
        group = lint_augroup,
        callback = function()
          if vim.bo.filetype ~= 'markdown' or vim.bo.buftype ~= '' or vim.bo.readonly or not vim.bo.modifiable then return end
          local path = vim.fs.normalize(vim.api.nvim_buf_get_name(0), { plain = true })
          if path == '' then return end

          -- Stdin has no filename. Give all config formats equal priority so the nearest wins.
          local cwd = vim.fs.root(path, { markdown_configs }) or vim.fs.dirname(path)
          if cwd == vim.fn.getcwd() then return lint.try_lint() end

          -- nvim-lint's cwd option uses :cd, which clears window and tab directories.
          local changed, previous = pcall(vim.fn.chdir, cwd)
          if not changed or previous == '' then return end
          local ok, err = pcall(lint.try_lint)
          vim.fn.chdir(previous)
          if not ok then error(err) end
        end,
      })
    end,
  },

  {
    'saghen/blink.cmp',
    version = '1.*',
    ---@module 'blink.cmp'
    ---@type blink.cmp.Config
    opts = {
      sources = {
        default = { 'lsp', 'path', 'snippets' },
      },

      -- The Lua matcher avoids downloading a native binary.
      fuzzy = { implementation = 'lua' },

      signature = { enabled = true },
    },
  },

  { 'rebelot/kanagawa.nvim', lazy = true, opts = { theme = 'dragon', commentStyle = { italic = false } } },

  {
    'folke/todo-comments.nvim',
    event = 'VimEnter',
    dependencies = { 'nvim-lua/plenary.nvim' },
    ---@module 'todo-comments'
    ---@type TodoOptions
    ---@diagnostic disable-next-line: missing-fields
    opts = { signs = false },
  },

  {
    'nvim-mini/mini.nvim',
    priority = 1000,
    config = function()
      vim.o.termguicolors = true
      vim.cmd.colorscheme 'rex'

      require('mini.ai').setup { n_lines = 500 }
      require('mini.surround').setup()

      local statusline = require 'mini.statusline'
      statusline.setup { use_icons = vim.g.have_nerd_font }

      ---@diagnostic disable-next-line: duplicate-set-field
      statusline.section_location = function() return '%2l:%-2v' end

      require('mini.files').setup {
        mappings = {
          go_in_plus = '<CR>',
          go_out = 'h',
          close = 'q',
        },
        options = { use_as_default_explorer = true },
      }
      vim.keymap.set('n', '<leader>e', function()
        local path = vim.api.nvim_buf_get_name(0)
        if not vim.uv.fs_stat(path) then
          local parent = vim.fs.dirname(path)
          path = parent and vim.fn.isdirectory(parent) == 1 and parent or nil
        end
        require('mini.files').open(path)
      end, { desc = 'Open Mini Files at current file' })
    end,
  },

  {
    'nvim-treesitter/nvim-treesitter',
    lazy = false,
    build = ':TSUpdate',
    branch = 'main',
    config = function()
      local parsers = {
        'bash',
        'c',
        'diff',
        'go',
        'gomod',
        'gosum',
        'html',
        'javascript',
        'json',
        'lua',
        'luadoc',
        'markdown',
        'markdown_inline',
        'python',
        'query',
        'toml',
        'tsx',
        'typescript',
        'vim',
        'vimdoc',
        'yaml',
        'zsh',
      }

      local treesitter = require 'nvim-treesitter'
      treesitter.install(parsers)
      vim.api.nvim_create_autocmd('FileType', {
        callback = function(args)
          local buf, filetype = args.buf, args.match

          local language = vim.treesitter.language.get_lang(filetype)
          if not language then return end
          if not vim.treesitter.language.add(language) then return end

          if vim.treesitter.query.get(language, 'highlights') then vim.treesitter.start(buf, language) end
          if vim.treesitter.query.get(language, 'indents') then vim.bo[buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()" end
        end,
      })
    end,
  },
}, { ---@diagnostic disable-line: missing-fields
  rocks = {
    enabled = false,
  },
  ui = {
    icons = vim.g.have_nerd_font and {} or {
      cmd = '⌘',
      config = '🛠',
      event = '📅',
      ft = '📂',
      init = '⚙',
      keys = '🗝',
      plugin = '🔌',
      runtime = '💻',
      require = '🌙',
      source = '📄',
      start = '🚀',
      task = '📌',
      lazy = '💤 ',
    },
  },
})

-- vim: ts=2 sts=2 sw=2 et
