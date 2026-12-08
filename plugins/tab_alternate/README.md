# tab_alternate

A Rex extension that makes Ctrl+Tab switch between your two most recently used
tabs, like Alt+Tab for windows. Press it again to go back.

## Install

With [Amber](https://github.com/rawnly/amber), add to `amber.setup` in your
Rex `init.lua`, then run `amber install`:

```lua
{ "jspiro/rex-plugins", subdir = "plugins/tab_alternate", main = "tab_alternate" },
```

## Options

Pass them as `opts` in the spec:

```lua
{
  "jspiro/rex-plugins", subdir = "plugins/tab_alternate", main = "tab_alternate",
  opts = {
    key = "ctrl+tab",       -- the key to bind; false binds nothing
    cross_session = false,  -- true also jumps back to tabs in other sessions
  },
},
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
