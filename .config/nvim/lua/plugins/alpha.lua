return {
  "goolord/alpha-nvim",
  dependencies = {
    "nvim-tree/nvim-web-devicons",
  },
  event = "VimEnter",

  config = function()
    local alpha = require("alpha")
    local dashboard = require("alpha.themes.dashboard")

    ------------------------------------------------------------------
    -- Highlights
    ------------------------------------------------------------------
    vim.api.nvim_set_hl(0, "AlphaHeader", { fg = "#7aa2f7" })
    vim.api.nvim_set_hl(0, "AlphaButtons", { fg = "#c0caf5" })
    vim.api.nvim_set_hl(0, "AlphaShortcut", { fg = "#9ece6a" })
    vim.api.nvim_set_hl(0, "AlphaFooter", { fg = "#565f89", italic = true })

    ------------------------------------------------------------------
    -- Header
    ------------------------------------------------------------------
    dashboard.section.header.val = {
      [[                                                                       ]],
      [[                                                                     ]],
      [[       ████ ██████           █████      ██                     ]],
      [[      ███████████             █████                             ]],
      [[      █████████ ███████████████████ ███   ███████████   ]],
      [[     █████████  ███    █████████████ █████ ██████████████   ]],
      [[    █████████ ██████████ █████████ █████ █████ ████ █████   ]],
      [[  ███████████ ███    ███ █████████ █████ █████ ████ █████  ]],
      [[ ██████  █████████████████████ ████ █████ █████ ████ ██████ ]],
      [[                                                                       ]],
    }

    dashboard.section.header.opts = {
      position = "center",
      hl = "AlphaHeader",
    }

    ------------------------------------------------------------------
    -- Botão helper
    ------------------------------------------------------------------
    local function button(sc, txt)
      local sc_after = sc:gsub("%s", ""):gsub("space", "<leader>")

      return {
        type = "button",
        val = txt,
        on_press = function()
          local key = vim.api.nvim_replace_termcodes(sc_after .. "<Ignore>", true, false, true)
          vim.api.nvim_feedkeys(key, "t", false)
        end,
        opts = {
          position = "center",
          shortcut = sc,
          cursor = 5,
          width = 50,
          align_shortcut = "right",
          hl = "AlphaButtons",
          hl_shortcut = "AlphaShortcut",
        },
      }
    end

    ------------------------------------------------------------------
    -- Ícones
    ------------------------------------------------------------------
    local icons = {
      find = "󰈞 ",
      file = " ",
      folder = "󰉋 ",
      text = "󰊄 ",
      git = "󰊢 ",
      misc = "󰘥 ",
    }

    ------------------------------------------------------------------
    -- Botões
    ------------------------------------------------------------------
    dashboard.section.buttons.val = {
      button("space f f", icons.find .. "Find files"),
      button("space f r", icons.file .. "Recent files"),
      button("space f g", icons.git .. "Git files"),
      button("space /", icons.text .. "Grep"),
      button("space l", icons.folder .. "Lazy"),
      button("space q", icons.misc .. "Quit"),
    }

    ------------------------------------------------------------------
    -- Footer
    ------------------------------------------------------------------
    local function footer()
      local stats = require("lazy").stats()
      local ms = math.floor(stats.startuptime * 100 + 0.5) / 100

      return "  Have fun with Neovim  "
        .. "󰀨 v"
        .. vim.version().major
        .. "."
        .. vim.version().minor
        .. "."
        .. vim.version().patch
        .. "  󰂖 "
        .. stats.count
        .. " plugins in "
        .. ms
        .. "ms"
    end

    dashboard.section.footer.val = footer()
    dashboard.section.footer.opts = {
      position = "center",
      hl = "AlphaFooter",
    }

    ------------------------------------------------------------------
    -- Layout
    ------------------------------------------------------------------
    local head_butt_padding = 2
    local occu_height = #dashboard.section.header.val + 2 * #dashboard.section.buttons.val + head_butt_padding

    local header_padding = math.max(0, math.ceil((vim.fn.winheight(0) - occu_height) * 0.25))

    dashboard.config.layout = {
      { type = "padding", val = header_padding },
      dashboard.section.header,
      { type = "padding", val = head_butt_padding },
      dashboard.section.buttons,
      { type = "padding", val = 1 },
      dashboard.section.footer,
    }

    ------------------------------------------------------------------
    -- Setup
    ------------------------------------------------------------------
    alpha.setup(dashboard.config)

    vim.api.nvim_create_autocmd("User", {
      pattern = "LazyVimStarted",
      callback = function()
        dashboard.section.footer.val = footer()
        pcall(vim.cmd.AlphaRedraw)
      end,
    })
  end,
}
