# tab_alternate

A Rex extension that makes Ctrl+Tab switch between your two most recently used
tabs, like Alt+Tab for windows. Press it again to go back.

## Install

```sh
git clone https://github.com/jspiro/rex-plugins ~/Coding/rex-plugins
~/Coding/rex-plugins/install.sh tab_alternate               # shows the change
~/Coding/rex-plugins/install.sh tab_alternate --no-dry-run  # makes it
```

To change the options, edit the `setup{}` call in the block it adds to
`init.lua`. Update with `git pull` and `rex config reload`. Remove with
`install.sh tab_alternate --uninstall --no-dry-run`.

## Options

```lua
require("tab_alternate").setup{
  key = "ctrl+tab",       -- the key to bind; false binds nothing
  cross_session = false,  -- true also jumps back to tabs in other sessions
}
```

It also appears in the command palette as "Alternate Last Two Tabs", and can be
run with `rex do tab_alternate`.

## How it works

It uses the server's per-client focus history (`focus_history.reverse`) to go
back to the most recent tab other than the current one, then asks the app to
show it with `session.select`. The app keeps its own visible tab, so the second
step is needed.

## Caveats

- Binding Ctrl+Tab replaces Rex's default "Show Next Tab" on that key.
  Cmd+Shift+] still shows the next tab.
- Tested with the Rex 1.0.2-preview.1 server and Rex for Mac 1.0.1-preview.1.
