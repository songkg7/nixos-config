return {
  "christoomey/vim-tmux-navigator",
  lazy = false,
  init = function() vim.g.tmux_navigator_no_wrap = 1 end,
  cmd = {
    "TmuxNavigateLeft",
    "TmuxNavigateDown",
    "TmuxNavigateUp",
    "TmuxNavigateRight",
  },
  -- <C-h/j/k/l> mappings live in after/plugin/herdr_nav.lua, which falls back to
  -- TmuxNavigate* outside herdr. Keep the commands, drop the duplicate mappings.
}
