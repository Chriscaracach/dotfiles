-- Claude Code IDE integration: runs the `claude` CLI (your subscription login).
-- From any other terminal, `claude` + /ide also connects to this nvim.
require("claudecode").setup({
  terminal = {
    provider = "native",
    split_side = "right",
    split_width_percentage = 0.4,
  },
})
