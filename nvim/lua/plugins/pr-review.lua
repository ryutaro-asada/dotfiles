return {
  {
    'pwntester/octo.nvim',
    cmd = 'Octo',
    dependencies = {
      'nvim-lua/plenary.nvim',
      'nvim-telescope/telescope.nvim',
      'nvim-tree/nvim-web-devicons',
    },
    opts = {
      picker = 'telescope',
      -- Open the right side of a review as the checked-out local file so LSP attaches.
      use_local_fs = true,
      -- Don't swap the other diff window to the comment thread on cursor move.
      -- Open it on demand with :Octo review thread.
      reviews = { auto_show_threads = false },
      -- The default <localleader><space> is <space><space> here (leader and
      -- localleader are both space), so a stray double space marked files
      -- Viewed on GitHub.
      mappings = {
        review_diff = { toggle_viewed = { lhs = '<localleader>vv', desc = 'toggle viewer viewed state' } },
        file_panel = { toggle_viewed = { lhs = '<localleader>vv', desc = 'toggle viewer viewed state' } },
      },
    },
    config = function(_, opts)
      require('octo').setup(opts)
      -- No folds in review diffs. :diffthis turns 'foldenable' back on, and
      -- show_diff is octo's only :diffthis call (no event fires after it), so
      -- wrap it. Relies on octo internals; recheck after octo updates.
      local FileEntry = require('octo.reviews.file-entry').FileEntry
      local show_diff = FileEntry.show_diff
      FileEntry.show_diff = function(self)
        show_diff(self)
        for _, bufid in ipairs({ self.left_bufid, self.right_bufid }) do
          for _, win in ipairs(vim.fn.win_findbuf(bufid)) do
            vim.wo[win].foldenable = false
          end
        end
      end
      -- octo marks every review buffer nomodifiable, including the local file
      -- it opens on the right with use_local_fs. Re-enable editing for that
      -- one; octo:// buffers hold GitHub content and stay read-only.
      vim.api.nvim_create_autocmd('BufWinEnter', {
        group = vim.api.nvim_create_augroup('octo_local_fs_editable', { clear = true }),
        callback = function(args)
          local ok, props = pcall(vim.api.nvim_buf_get_var, args.buf, 'octo_diff_props')
          if ok and props.split == 'RIGHT' and not args.file:match('^octo://') then
            vim.bo[args.buf].modifiable = true
          end
        end,
      })
    end,
  },
  {
    'sindrets/diffview.nvim',
    cmd = { 'DiffviewOpen', 'DiffviewClose', 'DiffviewFileHistory' },
    opts = {
      -- Open the HEAD side of a range like origin/develop...HEAD as the local
      -- file instead of a git blob, so LSP attaches there.
      default_args = {
        DiffviewOpen = { '--imply-local' },
      },
    },
  },
}
