return {
  {
    "prisma/vim-prisma",
    ft = "prisma",
  },
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        -- prisma-language-server is auto-installed by mason-lspconfig.
        -- It also provides formatting, so no conform entry is needed.
        prismals = {},
      },
    },
  },
}
