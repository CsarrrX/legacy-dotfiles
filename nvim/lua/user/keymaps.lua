-- TECLA LIDER --
vim.g.mapleader = " "
vim.g.maplocalleader = " "
local keymap = vim.keymap.set
-- FIN DE TECLA LIDER --

local function get_vimtex_root()
  return (vim.b.vimtex and vim.b.vimtex.root) or vim.fn.expand("%:p:h")
end

-- FIGURAS INKSCAPE --
-- Modo Insertar (<C-f>): Crear figura
keymap("i", "<C-f>", function()
  local root = get_vimtex_root()
  local line = vim.fn.getline(".")

  return string.format(
    '<Esc>:silent exec \'.!inkscape-figures create "%s" "%s/figures/"\'<CR><CR>:w<CR>',
    line,
    root
  )
end, { expr = true, silent = true, desc = "Crear figura con Inkscape" })

-- Modo Normal (<C-f>): Editar figura
keymap("n", "<C-f>", function()
  local root = get_vimtex_root()
  vim.fn.jobstart(string.format('inkscape-figures edit "%s/figures/"', root))
end, { silent = true, desc = "Editar figura con Inkscape en segundo plano" })
-- FIN DE FIGURAS INKSCAPE --

-- FIGURAS XOURNAL++ --
local uv = vim.uv or vim.loop

local function open_xournal_fig(name)
  local root = get_vimtex_root()
  local fig_dir = root .. "/figures"
  vim.fn.mkdir(fig_dir, "p")

  local xopp = fig_dir .. "/" .. name .. ".xopp"
  local pdf  = fig_dir .. "/" .. name .. ".pdf"
  local tpl  = vim.fn.simplify(root .. "/../style/template.xopp")

  -- Si es nueva, copia tu plantilla compacta (500x320 pt, fondo liso)
  if vim.fn.filereadable(xopp) == 0 and vim.fn.filereadable(tpl) == 1 then
    uv.fs_copyfile(tpl, xopp)
  end

  -- Al cerrar Xournal++: exporta a PDF y recorta bordes blancos automáticamente
  local cmd = string.format(
    "xournalpp %s && xournalpp -p %s %s && (command -v pdfcrop >/dev/null && pdfcrop --margins 4 %s %s >/dev/null 2>&1 || true)",
    vim.fn.shellescape(xopp),
    vim.fn.shellescape(pdf),
    vim.fn.shellescape(xopp),
    vim.fn.shellescape(pdf),
    vim.fn.shellescape(pdf)
  )

  vim.fn.jobstart({ "sh", "-c", cmd }, {
    on_exit = function(_, code)
      vim.schedule(function()
        if code == 0 then
          vim.notify("Figura exportada: figures/" .. name .. ".pdf", vim.log.levels.INFO)
        else
          vim.notify("Error al exportar figura: " .. name, vim.log.levels.ERROR)
        end
      end)
    end,
  })
end

-- Modo Insertar (<C-x>): escribe el nombre en la línea, presiona <C-x> y se abre Xournal++
keymap("i", "<C-x>", function()
  local raw = vim.api.nvim_get_current_line()
  local name = raw:match("^%s*(.-)%s*$"):gsub("%s+", "_"):gsub("[^%w_%-]", "")
  if name == "" then
    vim.notify("Escribe el nombre de la figura antes de presionar <C-x>", vim.log.levels.WARN)
    return
  end

  local row = vim.api.nvim_win_get_cursor(0)[1]
  vim.api.nvim_buf_set_lines(0, row - 1, row, false, {
    string.format("\\incxfig{%s}", name),
  })
  vim.cmd("stopinsert")
  vim.cmd("silent! write")
  open_xournal_fig(name)
end, { silent = true, desc = "Crear figura con Xournal++ desde la línea actual" })

-- Modo Normal (<leader>xf): crear figura pidiendo el nombre en un prompt
keymap("n", "<leader>xf", function()
  vim.ui.input({ prompt = "Nombre de la figura (Xournal++): " }, function(input)
    if not input or input == "" then return end
    local name = input:gsub("%s+", "_"):gsub("[^%w_%-]", "")
    local row = vim.api.nvim_win_get_cursor(0)[1]
    vim.api.nvim_buf_set_lines(0, row, row, false, {
      string.format("\\incxfig{%s}", name),
    })
    vim.cmd("silent! write")
    open_xournal_fig(name)
  end)
end, { silent = true, desc = "Nueva figura en Xournal++" })

-- Modo Normal (<leader>xe): edita la figura de la línea actual, o abre rofi para elegir una
keymap("n", "<leader>xe", function()
  local line = vim.api.nvim_get_current_line()
  local name = line:match("\\incxfig%[.-%]%{(.-)%}")
    or line:match("\\incxfig%{(.-)%}")
    or line:match("\\xfig%[.-%]%{(.-)%}")
    or line:match("\\xfig%{(.-)%}")

  if name then
    open_xournal_fig(name)
    return
  end

  local fig_dir = get_vimtex_root() .. "/figures"
  local pick_cmd = string.format(
    "ls -1 %s/*.xopp 2>/dev/null | xargs -r -n1 basename -s .xopp | rofi -dmenu -i -p 'Xournal++'",
    vim.fn.shellescape(fig_dir)
  )
  vim.fn.jobstart({ "sh", "-c", pick_cmd }, {
    stdout_buffered = true,
    on_stdout = function(_, data)
      local picked = data and data[1] and data[1]:gsub("^%s*(.-)%s*$", "%1") or ""
      if picked ~= "" then
        vim.schedule(function()
          open_xournal_fig(picked)
        end)
      end
    end,
  })
end, { silent = true, desc = "Editar figura en Xournal++" })
-- FIN DE FIGURAS XOURNAL++ --
