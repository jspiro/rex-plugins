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
    cross_session = true,   -- false stays in the current session
  },
},
```

### `cross_session`

With `true`, the default, the previous tab can be in another session, so
Ctrl+Tab works like Alt+Tab across everything open on a host. Go from tab A to
tab C in one session, then from X to Z in another, and it toggles between Z
and C.

With `false`, Ctrl+Tab stays in the session you are in. It toggles between
your two most recent tabs there. Switch to another session and press it, and
it toggles that session's tabs instead. In a session with one tab it does
nothing.

Either way it stays on one host: your Mac's sessions, or one remote host's
sessions, because each host keeps its own focus history.

It also appears in the command palette as "Alternate Last Two Tabs", and can be
run with `rex do tab_alternate`.

## How it works

The first press asks Rex's focus history (`focus_history.reverse`) for the most
recent other tab, then remembers that tab and the current one as a pair. Later
presses flip between the pair, so the app's own tab changes can't pull it
elsewhere. Moving to a tab outside the pair starts a new one on the next press.
The pair is kept in Amber's data directory for the plugin.

It shows the tab with the app's Go to Session action. For a session on a remote
host it asks the app through its connection to that host, which needs Remote
Control turned on in the app's settings.

## Caveats

- Binding Ctrl+Tab replaces Rex's default "Show Next Tab" on that key.
  Cmd+Shift+] still shows the next tab.
- Each host keeps its own focus history, so Ctrl+Tab switches between tabs on
  one host at a time: your Mac's sessions, or one remote host's sessions.
- Tested with the Rex 1.0.2-preview.1 server and Rex for Mac 1.0.1-preview.1.
