-- tab_alternate: switch between the two most recently used tabs in Rex.
--
-- An Amber plugin (https://github.com/rawnly/amber):
--   { "jspiro/rex-plugins", subdir = "plugins/tab_alternate", main = "tab_alternate" }
--
-- Options: key (default "ctrl+tab"; false binds nothing),
--          cross_session (default true; false stays in the current session).

local M = {}

-- The pair of tabs Ctrl+Tab is toggling, kept in a file so it survives between
-- key presses. Rex's focus history only picks the partner for a new pair: it
-- also records the app's own tab changes, so it drifts when used every time.
local state_dir

local function state_path()
  return state_dir .. "/pair.json"
end

local function load_pair()
  local f = io.open(state_path(), "r")
  if not f then return nil end
  local text = f:read("*a")
  f:close()
  local ok, pair = pcall(rex.json.decode, text)
  if ok and type(pair) == "table" then return pair end
end

local function save_pair(pair)
  local f = io.open(state_path(), "w")
  if not f then
    rex.exec({ "mkdir", "-p", state_dir })
    f = io.open(state_path(), "w")
  end
  if f then f:write(rex.json.encode(pair)); f:close() end
end

local function same(a, b)
  return a ~= nil and b ~= nil and a.server == b.server
    and a.session_id == b.session_id and a.window_id == b.window_id
end

-- Rex for Mac runs actions on its own server, even for a session on a remote
-- host; ctx.server names that host, and its calls must go there.
local function server_for(name)
  if name then return rex.server(name) end
  return rex
end

local function attached(client, session_id)
  for _, id in ipairs(client.session_ids or {}) do
    if id == session_id then return true end
  end
  return false
end

-- The app connections to a remote server that hold a session. The app keeps
-- two connections per server and only one has the window.
local function remote_apps(api, session_id)
  local list, err = api.call("client.list")
  if list == nil then error(err, 0) end
  local apps = {}
  for _, c in ipairs(list.clients or {}) do
    if (c.info or {}).kind == "app" and attached(c, session_id) then
      apps[#apps + 1] = c.client_id
    end
  end
  return apps
end

-- Go to Session only finds sessions on the server that is asked, so for a
-- remote session ask the app through its connection to that server.
local function select_remote(loc)
  local api = rex.server(loc.server)
  local args = { session_id = loc.session_id, window_id = loc.window_id }
  local last = "the Rex app has no connection to " .. loc.server .. " showing that session"
  for _, id in ipairs(remote_apps(api, loc.session_id)) do
    local _, err = api.call("client.perform", {
      client_id = id, action = "session.select", args = args, timeout_ms = 5000,
    })
    if err == nil then return end
    last = tostring(err)
  end
  error("tab_alternate: " .. last, 0)
end

local function go(loc)
  if loc.server then return select_remote(loc) end
  rex.client.queue("session.select", { session_id = loc.session_id, window_id = loc.window_id })
end

local function here(ctx)
  local view, err = server_for(ctx.server).session.view{ session_id = ctx.session_id }
  if view == nil then error(err, 0) end
  return { server = ctx.server, session_id = ctx.session_id, window_id = view.active_window_id }
end

-- The most recent other tab in Rex's focus history, on the current server.
local function previous(ctx, loc, cross_session)
  local req = { not_window_id = loc.window_id }
  if not cross_session then req.session_id = ctx.session_id end
  local res, err = server_for(ctx.server).call("focus_history.reverse", req)
  if res == nil then error(err, 0) end
  if not res.reversed then return nil end
  return { server = ctx.server, session_id = res.session_id, window_id = res.window_id }
end

local function partner(pair, loc)
  if pair == nil then return nil end
  if same(loc, pair[1]) then return pair[2] end
  if same(loc, pair[2]) then return pair[1] end
end

local function alternate(ctx, cross_session)
  local loc = here(ctx)
  local target = partner(load_pair(), loc)
  if not target then
    target = previous(ctx, loc, cross_session)
    if not target then return end
    save_pair({ loc, target })
  end
  if ctx.client_id then go(target) end
end

---@param opts? table
---@param ctx? AmberPluginContext
function M.setup(opts, ctx)
  opts = opts or {}
  state_dir = (ctx and ctx.data_dir)
    or ((os.getenv("HOME") or "") .. "/.local/state/rex/tab_alternate")
  local key = opts.key
  if key == nil then key = "ctrl+tab" end
  rex.action{
    name     = "tab_alternate",
    title    = "Alternate Last Two Tabs",
    category = "Tabs",
    run      = function(ctx) alternate(ctx, opts.cross_session ~= false) end,
  }
  if key then rex.bind(key, "tab_alternate") end
end

return M
