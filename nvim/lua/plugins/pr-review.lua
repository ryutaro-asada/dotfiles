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
      -- Don't create a pending review ("started a review" on GitHub) just by
      -- opening one. :Octo review resumes a pending review if there is one and
      -- otherwise opens in browse mode; the pending review is created right
      -- before the first comment or submit. :Octo review start still creates
      -- it up front.
      local reviews = require('octo.reviews')
      local commands = require('octo.commands')
      local Review = reviews.Review
      local function ensure_pending(review)
        if not review or review.id ~= -1 then
          return
        end
        local query = require('octo.gh.graphql')('start_review_mutation', review.pull_request.id)
        local out, err = require('octo.gh').api.graphql({ f = { query = query }, opts = { mode = 'sync' } })
        local ok, resp = pcall(vim.json.decode, out or '')
        if not (ok and resp.data and resp.data.addPullRequestReview) then
          vim.notify('octo: failed to start review: ' .. (err or ''), vim.log.levels.ERROR)
          return
        end
        local pr_review = resp.data.addPullRequestReview.pullRequestReview
        review.id = pr_review.id
        review:update_threads(pr_review.pullRequest.reviewThreads.nodes)
      end
      local function lazily(fn, cond)
        return function(...)
          if not cond or cond() then
            ensure_pending(reviews.get_current_review())
          end
          return fn(...)
        end
      end
      Review.start_or_resume = function(self)
        self:retrieve(function(resp)
          for _, r in ipairs(resp.data.repository.pullRequest.reviews.nodes) do
            if r.viewerDidAuthor then
              self.id = r.id
              self:update_threads(resp.data.repository.pullRequest.reviewThreads.nodes)
              self:initiate()
              return
            end
          end
          self:browse()
        end)
      end
      reviews.add_review_comment = lazily(reviews.add_review_comment)
      reviews.submit_review = lazily(reviews.submit_review)
      local in_thread = function()
        local buffer = require('octo.utils').get_current_buffer()
        return buffer and buffer:isReviewThread()
      end
      commands.add_pr_issue_or_review_thread_comment = lazily(commands.add_pr_issue_or_review_thread_comment, in_thread)
      local comment_cmds = commands.commands.comment
      comment_cmds.add = lazily(comment_cmds.add, function()
        return require('octo.utils').in_diff_window()
      end)
      comment_cmds.suggest = lazily(comment_cmds.suggest)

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
