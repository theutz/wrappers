# LazyVim extras

Each LazyVim extra is ported as a pair of files:

| What | Where |
| --- | --- |
| Plugins + tools (LSPs, formatters, linters, debug adapters) | `_extras/<spec>.nix` |
| lze specs (keys, events, setup) | `lua/plugins/extras/<category>/<name>.lua`, or `lua/plugins/lang/<name>.lua` for languages |

`<spec>` is the spec name: `<category>-<name>` (e.g. `editor-dial`,
`lang-go`, `dap-core`). Every lze spec in the Lua file sets
`for_cat = "<spec>"`, so `specs.<spec>.enable = false` (or deleting the
`.nix` file) removes the plugins, drops the tools from `PATH`, and disables
the Lua side.

Fragments are imported automatically by `module.nix`; Lua files are imported
automatically by `init.lua`. The `_` prefix keeps import-tree from loading
this directory as flake-parts modules.
