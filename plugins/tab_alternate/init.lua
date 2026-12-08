-- tab_alternate: switch between the two most recently used tabs in Rex.
--
-- Installed by rex-plugins' install.sh, which adds to init.lua:
--   dofile(".../plugins/tab_alternate/init.lua").setup{}
--
-- Options: key (default "ctrl+tab"; false binds nothing),
--          cross_session (default false; true also jumps to tabs in other sessions).

local M = {}

local function alternate(ctx, cross_session)
  local view, err = rex.session.view{}
  if view == nil then error(err, 0) end
  local req = { not_window_id = view.active_window_id }
  if not cross_session then req.session_id = ctx.session_id end
  local res, rerr = rex.call("focus_history.reverse", req)
  if rerr ~= nil then error(rerr, 0) end
  -- The app keeps its own visible tab, so ask it to show the one focus went back to.
  if res.reversed and ctx.client_id then
    rex.client.queue("session.select", {
      session_id = res.session_id,
      window_id  = res.window_id,
    })
  end
end

function M.setup(opts)
  opts = opts or {}
  local key = opts.key
  if key == nil then key = "ctrl+tab" end
  rex.action{
    name     = "tab_alternate",
    title    = "Alternate Last Two Tabs",
    category = "Tabs",
    run      = function(ctx) alternate(ctx, opts.cross_session) end,
  }
  if key then rex.bind(key, "tab_alternate") end
end

return M
