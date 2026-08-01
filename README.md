# quint-registry

A [mason.nvim](https://github.com/mason-org/mason.nvim) registry for
[Quint](https://quint.sh) tooling.

## Packages

| Package | Source |
| --- | --- |
| `quint-language-server` | `@informalsystems/quint-language-server` |
| `quint` | `@informalsystems/quint` |

## Usage

```lua
require("mason").setup({
  registries = {
    "github:xixa/quint-registry",
    "github:mason-org/mason-registry",
  },
})
```

Listing `registries` replaces the default, so the core registry must be
included explicitly or every other package becomes unresolvable.

Then `:MasonInstall quint-language-server quint`.

## `ensure_installed` will not resolve these packages

`mason-lspconfig`'s `ensure_installed = { "quint" }` does **not** work here,
and that is deliberate. Resolving a name that way requires the package to
declare a `neovim: { lspconfig: ... }` key, which these definitions omit: it
would make `mason-lspconfig` call `vim.lsp.enable('quint')` against a config
that may not be registered yet, creating a load-order dependency on the
plugin. Enablement belongs to [quint.nvim](https://github.com/xixa/quint.nvim)
instead.

Install by package name -- `:MasonInstall quint-language-server quint`, or
`ensure_installed` in a tool installer that takes Mason package names
directly, such as
[mason-tool-installer.nvim](https://github.com/WhoIsSethDaniel/mason-tool-installer.nvim).

For editor integration see [quint.nvim](https://github.com/xixa/quint.nvim).
