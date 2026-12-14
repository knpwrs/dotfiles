rex.bind("shift+cmd+r", "client.tab.rename")

-- Two pickers for what's on the focused pane's screen, bottom of the screen first:
--   cmd+o / shift+cmd+o open a link in terminal-browser in a split; shift also focuses it.
--   shift+cmd+f copies text, like tmux-fingers and tmux-thumbs: URLs, paths, git SHAs,
--   UUIDs, IP addresses, emails, hex colors and numbers of 4 digits or more.
-- In both, #1234 is a GitHub pull request and !1234 a GitLab merge request. Its URL is
-- looked up with gh or glab in the pane's directory.
local terminal = "com.superlogical.terminal"

-- Raise a (nil, err) result as the action's error, or pass the value through.
local function must(value, err)
  if value == nil then error(err, 0) end
  return value
end

local function screen(block_id, format)
  return rex.block.call(terminal, "format", {
    block_id = block_id,
    area     = { from = { tag = "active", x = 0, y = 0 } },
    format   = format,
    unwrap   = format == nil or nil,
  })
end

local path_chars = "[%w%.%-_@$~%[%]+]"

-- Returns the id, kind and icon of what a word on screen is, or nothing.
local function classify(token, diff_line)
  local url = token:match("https?://%w[^%s]*")
  if url then return url, "URL", "link" end
  if token:match("^[%w%._%%+%-]+@[%w%.%-]+%.%a%a+$") then return token, "Email", "person" end
  if token:match("^%x+%-%x+%-%x+%-%x+%-%x+$") and #token == 36 then return token, "UUID", "tag" end
  local ip = token:match("^(%d+%.%d+%.%d+%.%d+)")
  if ip then
    for part in ip:gmatch("%d+") do if tonumber(part) > 255 then ip = nil break end end
    if ip then return ip, "IP address", "server" end
  end
  -- #1234 and !1234 before colors, so an all-digit #123456 counts as a pull request.
  local pr = token:match("^#(%d+)$")
  if pr then return "pr:" .. pr, "Pull request", "branch" end
  local mr = token:match("^!(%d+)$")
  if mr then return "mr:" .. mr, "Merge request", "branch" end
  if token:match("^#%x%x%x%x%x%x$") then return token, "Color", "tag" end
  if #token >= 7 and #token <= 40 and token:match("^%x+$") and token:match("%d") and token:match("%a") then
    return token, "Git SHA", "branch"
  end
  if token:match("^%d%d%d%d+$") then return token, "Number", "tag" end
  local path = token:match(path_chars .. "*/" .. path_chars:sub(1, -2) .. "/]+")
  if path and #path >= 3 then
    if diff_line then path = path:gsub("^[ab]/", "") end
    return path, "Path", path:match("/$") and "folder" or "document"
  end
end

-- Everything classify recognizes on screen, top to bottom, each once.
local function screen_matches(block_id)
  local text, err = screen(block_id)
  if text == nil then return nil, err end

  local matches, seen = {}, {}
  for line in text.content:gmatch("[^\n]+") do
    local diff_line = line:match("^%-%-%- ") or line:match("^%+%+%+ ") or line:match("^diff %-%-git ")
    for token in line:gmatch("[^%s\"'`<>()%[%]{}|,]+") do
      token = token:gsub("[.,;:!?]+$", "")
      local id, kind, icon = classify(token, diff_line)
      if id and not seen[id] then
        seen[id] = true
        table.insert(matches, { id = id, title = (id:gsub("^pr:", "#"):gsub("^mr:", "!")), kind = kind, icon = icon })
      end
    end
  end
  return matches
end

local entities = { amp = "&", quot = '"', ["#39"] = "'", lt = "<", gt = ">", nbsp = " " }

local function unescape(s)
  return (s:gsub("&(#?%w+);", function(name)
    if entities[name] then return entities[name] end
    local n = tonumber(name:match("^#(%d+)$"))
    return n and utf8.char(n) or nil
  end))
end

-- Links on screen: hyperlinks a program wrote with OSC 8, whose text can differ from
-- the URL, then the URLs, pull requests and merge requests screen_matches finds.
local function screen_links(block_id)
  local html, err = screen(block_id, "html")
  if html == nil then return nil, err end
  local matches, err2 = screen_matches(block_id)
  if matches == nil then return nil, err2 end

  local links, seen = {}, {}
  -- Rex's HTML doesn't close <a> where the link text ends, so the label is the text up
  -- to the next tag.
  for href, label in html.content:gmatch('<a href="([^"]+)"[^>]*>([^<]*)') do
    href, label = unescape(href), unescape(label):match("^%s*(.-)%s*$")
    if href:match("^https?://") and not seen[href] then
      seen[href] = true
      local labeled = label ~= "" and label ~= href
      table.insert(links, { id = href, title = labeled and label or href, subtitle = labeled and href or nil, kind = "URL", icon = "link" })
    end
  end
  for _, m in ipairs(matches) do
    if (m.kind == "URL" or m.kind == "Pull request" or m.kind == "Merge request") and not seen[m.id] then
      seen[m.id] = true
      table.insert(links, m)
    end
  end
  return links
end

-- Shows matches in the palette, bottom of the screen first, and returns the chosen id.
local function pick(title, matches, empty)
  if #matches == 0 then error(empty, 0) end
  local items = {}
  for i = #matches, 1, -1 do
    local m = matches[i]
    table.insert(items, { id = m.id, title = m.title, subtitle = m.subtitle, detail = m.kind, icon = m.icon })
  end
  return rex.ui.pick{ title = title, items = items }
end

-- The URL of a pr:1234 or mr:1234 id, from gh or glab; any other id as it is.
local function resolve(block_id, id)
  local kind, number = id:match("^(%a%a):(%d+)$")
  if kind == nil then return id end
  local cmd = kind == "pr"
    and { "gh", "pr", "view", number, "--json", "url", "--jq", ".url" }
    or { "sh", "-c", 'glab mr view "$1" -F json | jq -r .web_url', "sh", number }
  local r, err = rex.exec.session(cmd, { block = block_id, timeout = 20 })
  if r == nil then return nil, err end
  local url = r.output:match("https?://%S+")
  if not r.ok or url == nil then
    local what = kind == "pr" and "pull request #" or "merge request !"
    return nil, "Couldn't find " .. what .. number .. ": " .. r.output:gsub("%s+$", "")
  end
  return url
end

rex.action{
  name     = "open_link_in_browser",
  title    = "Open Link in Browser Split",
  keywords = "url link terminal-browser web",
  args     = { url = "string?", focus = "boolean?" },
  run      = function(ctx, args)
    local id = args.url
    if id == nil then
      id = pick("Open Link in Browser Split", must(screen_links(ctx.block_id)), "No links on screen")
      if id == nil then return end
    end
    must(rex.session.new_split{
      anchor_id = ctx.block_id,
      direction = "horizontal",
      side      = "after",
      focus     = args.focus == true,
      layout    = rex.layout.block{
        flavor  = terminal .. ".shell",
        options = { command = { "terminal-browser", "open", must(resolve(ctx.block_id, id)) } },
      },
    })
  end,
}

rex.bind("cmd+o", "open_link_in_browser")
rex.bind("shift+cmd+o", "open_link_in_browser", { focus = true })

rex.action{
  name     = "copy_from_screen",
  title    = "Copy from Screen",
  keywords = "fingers thumbs hints copy url path sha uuid ip",
  run      = function(ctx)
    local id = pick("Copy from Screen", must(screen_matches(ctx.block_id)), "Nothing to copy on screen")
    if id == nil then return end
    local r = must(rex.exec({ "pbcopy" }, { stdin = must(resolve(ctx.block_id, id)) }))
    if not r.ok then error(r.stderr, 0) end
  end,
}

rex.bind("shift+cmd+f", "copy_from_screen")

-- ctrl+space opens navi in a floating pane, in the focused pane's directory. The command
-- you pick is typed into the focused pane without running it. See ~/.bin/navi-rex.
rex.action{
  name     = "navi",
  title    = "Open navi",
  keywords = "cheatsheet cheat command snippet",
  run      = function(ctx)
    local cwd
    local p = rex.block.call(terminal, "pwd", { block_id = ctx.block_id })
    if p and p.pwd then
      cwd = p.pwd:gsub("^file://[^/]*", ""):gsub("%%(%x%x)", function(h) return string.char(tonumber(h, 16)) end)
    end

    must(rex.session.new_layer{
      bounds = { x = 0.1, y = 0.15, w = 0.8, h = 0.7 },
      focus  = true,
      layout = rex.layout.block{
        flavor  = terminal .. ".shell",
        options = { command = { "navi-rex", ctx.block_id }, cwd = cwd },
      },
    })
  end,
}

rex.bind("ctrl+space", "navi")
