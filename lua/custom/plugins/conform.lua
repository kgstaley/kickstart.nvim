return {
  -- Autoformat
  'stevearc/conform.nvim',
  event = { 'BufWritePre' },
  cmd = { 'ConformInfo' },
  keys = {
    {
      '<leader>f',
      function()
        require('conform').format { async = true, lsp_format = 'fallback' }
      end,
      mode = '',
      desc = '[F]ormat buffer',
    },
  },
  config = function()
    local conform = require 'conform'

    conform.setup {
      notify_on_error = false,
      -- Changed: Simplified format_on_save to make it more reliable
      format_on_save = function(bufnr)
        -- Disable format on save for specific filetypes
        local disable_filetypes = { c = true, cpp = true }
        if disable_filetypes[vim.bo[bufnr].filetype] then
          return
        end
        -- Return format options for auto-formatting
        return {
          timeout_ms = 500,
          lsp_format = 'fallback',
        }
      end,
      formatters_by_ft = {
        lua = { 'stylua' },
        javascript = { 'prettierd' },
        typescript = { 'prettierd' },
        typescriptreact = { 'prettierd' },
        javascriptreact = { 'prettierd' },
        ruby = function(bufnr)
          -- Simple check for rubocop config in project
          if vim.fn.findfile('.rubocop.yml', '.;') ~= '' or vim.fn.findfile('.rubocop.yaml', '.;') ~= '' then
            return { 'rubocop' }
          end

          -- Default to standardrb
          return { 'standardrb' }
        end,
        go = { 'gofmt' },
        rust = { 'rustfmt' },
        html = { 'prettierd' },
      },
      formatters = {},
    }

    -- Custom command to run conform formatter for given language
    vim.api.nvim_create_user_command('Format', function(args)
      local range = nil
      if args.count ~= -1 then
        local end_line = vim.api.nvim_buf_get_lines(0, args.line2 - 1, args.line2, true)[1]
        range = {
          start = { args.line1, 0 },
          ['end'] = { args.line2, end_line:len() },
        }
      end
      conform.format { async = true, lsp_fallback = true, range = range }
    end, { range = true })
  end,
}
