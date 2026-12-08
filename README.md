# rex-plugins

Extensions for [Rex](https://www.superlogical.com/rex), written in Lua.

| Plugin | What it does |
| --- | --- |
| [tab_alternate](plugins/tab_alternate) | Ctrl+Tab switches between your two most recently used tabs. |

## Install a plugin

```sh
git clone https://github.com/jspiro/rex-plugins ~/Coding/rex-plugins
~/Coding/rex-plugins/install.sh <plugin>               # dry run: shows the change
~/Coding/rex-plugins/install.sh <plugin> --no-dry-run  # links it and reloads Rex
```

`install.sh` links `~/.config/rex/plugins/<plugin>` to the checkout, so
`git pull` updates every installed plugin, and adds a marked block to
`init.lua` that loads it:

```lua
-- >>> rex-plugins: tab_alternate >>>
dofile("/Users/you/.config/rex/plugins/tab_alternate/init.lua").setup{}
-- <<< rex-plugins: tab_alternate <<<
```

Add `--uninstall` to remove the block and the link. It honors `REX_CONFIG`
and `XDG_CONFIG_HOME`.
