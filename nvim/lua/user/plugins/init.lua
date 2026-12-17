return {
  -- TREESITTER --
  {
    "nvim-treesitter/nvim-treesitter",
    branch = "master", 
    build = ":TSUpdate",
    config = function()
      require("nvim-treesitter.configs").setup({
        ensure_installed = { "r", "rnoweb", "c", "lua", "vim", "vimdoc" },
        highlight = { enable = true },
      })
    end,
  },
  -- FIN DE TREESITTER --
  
  -- ESTÉTICA --
  {
    "folke/tokyonight.nvim",
    lazy = false,
    priority = 1000,
    config = function() vim.cmd([[colorscheme tokyonight]]) end,
  }, 
  -- FIN DE ESTÉTICA --

  -- VIMTEX -- 
  {
    "lervag/vimtex",
    lazy = false,
    tag = "v2.15",
    init = function()
      vim.g.vimtex_view_method = "zathura"
      vim.keymap.set('n', '<leader>ll', '<cmd>VimtexView<CR>', { desc = 'Ver PDF en Zathura' })
      vim.keymap.set('n', '<leader>lc', '<cmd>VimtexCompile<CR>', { desc = 'Compilación continua (Toggle)' })
    end,
  },
  -- FIN DE VIMTEX --

  -- R.NVIM --
  {
    "R-nvim/R.nvim",
    lazy = false,
    config = function()
      local opts = {
        R_args = {"--quiet", "--no-save"},
        hook = {
          on_filetype = function()
            vim.api.nvim_buf_set_keymap(0, "n", "<Enter>", "<Plug>RDSendLine", {})
            vim.api.nvim_buf_set_keymap(0, "v", "<Enter>", "<Plug>RSendSelection", {})
          end
        },
        pdfviewer = "zathura",
      }
      require("r").setup(opts)
    end,
  },
  -- FIN DE R.NVIM --

  -- LUASNIP --
  {
    "L3MON4D3/LuaSnip",
    lazy = false, 
    config = function()
      local ls = require("luasnip")

      -- Configuración del motor
      ls.config.set_config({
        history = true, 
        updateevents = "TextChanged,TextChangedI", 
        enable_autosnippets = true, 
      })

      require("luasnip.loaders.from_lua").load({ paths = "~/.config/nvim/lua/user/snippets" })

      local keymap = vim.keymap.set
      
      -- Tecla TAB 
      keymap({"i", "s"}, "<Tab>", function()
        if ls.expand_or_jumpable() then
          ls.expand_or_jump()
        else
          vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes("<Tab>", true, false, true), "n", false)
        end
      end, { silent = true })

      keymap({"i", "s"}, "<S-Tab>", function()
        if ls.jumpable(-1) then
          ls.jump(-1)
        end
      end, { silent = true })
      
      -- Recargar config 
      keymap("n", "<leader>r", ":source ~/.config/nvim/init.lua<CR>", { desc = "Recargar Config" })
    end,
  },
  -- FIN DE LUASNIP --
    
  -- AUTOCOMPLETADO -- 
    {
    "hrsh7th/nvim-cmp",
    event = "InsertEnter",
    dependencies = {
      "L3MON4D3/LuaSnip",
      "saadparwaiz1/cmp_luasnip",
      "hrsh7th/cmp-nvim-lsp",
      "hrsh7th/cmp-buffer",
      "hrsh7th/cmp-path",
    },
    config = function()
      local cmp = require("cmp")
      local ls = require("luasnip")

      cmp.setup({
        snippet = {
          expand = function(args)
            ls.lsp_expand(args.body)
          end,
        },
        mapping = {
          ["<CR>"] = cmp.mapping.confirm({ select = true }),

          ["<C-Space>"] = cmp.mapping.complete(),

          ["<C-n>"] = cmp.mapping(function(fallback)
            if cmp.visible() then
              cmp.select_next_item()
            elseif ls.expand_or_jumpable() then
              ls.expand_or_jump()
            else
              fallback()
            end
          end, { "i", "s" }),

          ["<C-p>"] = cmp.mapping(function(fallback)
            if cmp.visible() then
              cmp.select_prev_item()
            elseif ls.jumpable(-1) then
              ls.jump(-1)
            else
              fallback()
            end
          end, { "i", "s" }),
        },
        sources = {
          { name = "nvim_lsp" },
          { name = "luasnip" },
          { name = "buffer" },
          { name = "path" },
        },
      })
    end,
  },
  -- FIN DE AUTOCOMPLETADO -- 

  -- LSP --
  {
    "neovim/nvim-lspconfig",
      lazy = false,
      config = function()
    
      -- PYTHON
      vim.lsp.config.pyright = {
        cmd = { "pyright-langserver", "--stdio" },
        root_markers = { "pyproject.toml", ".git" },
      }
  
      vim.api.nvim_create_autocmd("FileType", {
        pattern = "python",
        callback = function(ev)
          vim.lsp.start(vim.lsp.config.pyright, {
            bufnr = ev.buf,
          })
        end,
      })
  
      -- C / C++
      vim.lsp.config.clangd = {
        cmd = { "clangd" },
        root_markers = { "compile_commands.json", ".git" },
      }
  
      vim.api.nvim_create_autocmd("FileType", {
        pattern = { "c", "cpp" },
        callback = function(ev)
          vim.lsp.start(vim.lsp.config.clangd, {
            bufnr = ev.buf,
          })
        end,
      })
  
      -- LaTeX 
      vim.lsp.config.texlab = {
        cmd = { "texlab" },
        filetypes = { "tex", "plaintex", "bib" },
        root_markers = { ".git", "master.tex" },
  
        settings = {
          texlab = {
            completion = {
              enabled = true, 
            },
  
            diagnostics = {
              ignoredPatterns = {
                "Overfull",
                "Underfull",
              },
            },
  
            build = {
              executable = "latexmk",
              args = {
                "-pdf",
                "-interaction=nonstopmode",
                "-synctex=1",
                "%f",
              },
              onSave = false,
            },
  
            forwardSearch = {
              executable = "zathura",
              args = {
                "--synctex-forward",
                "%l:1:%f",
                "%p",
              },
            },
          },
        },
      }
  
      vim.api.nvim_create_autocmd("FileType", {
        pattern = { "tex", "plaintex", "bib" },
        callback = function(ev)
          vim.lsp.start(vim.lsp.config.texlab, {
            bufnr = ev.buf,
          })
        end,
      })

      -- R
      vim.lsp.config.r_language_server = {
        cmd = { "R", "--slave", "-e", "languageserver::run()" },
        root_markers = { ".git", ".Rproj" },
      }

      vim.api.nvim_create_autocmd("FileType", {
        pattern = { "r", "rmd" },
        callback = function(ev)
          vim.lsp.start(vim.lsp.config.r_language_server, {
            bufnr = ev.buf,
          })
        end,
      })
  
      -- Keymaps LSP 
      vim.api.nvim_create_autocmd("LspAttach", {
        callback = function(ev)
          local opts = { buffer = ev.buf }
          vim.keymap.set("n", "gd", vim.lsp.buf.definition, opts)
          vim.keymap.set("n", "K", vim.lsp.buf.hover, opts)
          vim.keymap.set("n", "<leader>rn", vim.lsp.buf.rename, opts)
          vim.keymap.set("n", "gl", vim.diagnostic.open_float, opts)
        end,
      })
  
    end,
  },
  -- FIN DE LSP --

  -- TELESCOPE --
  {
    'nvim-telescope/telescope.nvim',
    tag = '0.1.8',
    dependencies = { 
        'nvim-lua/plenary.nvim',
        { 'nvim-telescope/telescope-fzf-native.nvim', build = 'make' }
    },
    config = function()
        local builtin = require('telescope.builtin')
        
        -- Definición de Keymaps
        vim.keymap.set('n', '<leader>ff', builtin.find_files, { desc = 'Telescope find files' })
        vim.keymap.set('n', '<leader>fg', builtin.live_grep, { desc = 'Telescope live grep' })

        -- Configuración de Telescope
        require('telescope').setup({})
        require('telescope').load_extension('fzf')
    end
  },
  -- FIN DE TELESCOPE --

  -- LEAN --
  {
  "Julian/lean.nvim",
  event = { "BufReadPre *.lean", "BufNewFile *.lean" },
  dependencies = {
    "neovim/nvim-lspconfig",
    "nvim-lua/plenary.nvim",
    -- Opcional, pero recomendado para autocompletado y navegación:
    "hrsh7th/nvim-cmp",
    "nvim-telescope/telescope.nvim",
  },
  opts = {
    mappings = true, -- habilita atajos con <LocalLeader> (ej. <LocalLeader>i para el Infoview)
  },
  -- FIN DE LEAN --
}
}
