# rex-plugins

Extensions for [Rex](https://www.superlogical.com/rex), written in Lua and
installed with [Amber](https://github.com/rawnly/amber), the Rex plugin manager.

| Plugin | What it does |
| --- | --- |
| [tab_alternate](plugins/tab_alternate) | Ctrl+Tab switches between your two most recently used tabs. |

## Install a plugin

With Amber set up, add the plugin to `amber.setup` in your Rex `init.lua`:

```lua
amber.setup({
  plugins = {
    { "jspiro/rex-plugins", subdir = "plugins/tab_alternate", main = "tab_alternate" },
  },
})
```

Then run `amber install`. Each plugin lives in `plugins/<name>/lua/<name>/`,
so declare `subdir` and `main` as above.
