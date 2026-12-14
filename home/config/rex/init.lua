rex.bind("shift+cmd+r", "client.tab.rename")

-- Pick a link on the focused pane's screen and open it in terminal-browser in a split.
-- cmd+o keeps focus where it was; shift+cmd+o moves focus to the new split.
-- #1234 on screen is a GitHub pull request and !1234 a GitLab merge request, looked up
-- with gh or glab in the pane's directory.
local terminal = "com.superlogical.terminal"

local entities = { amp = "&", quot = '"', ["#39"] = "'", lt = "<", gt = ">", nbsp = " " }

local function unescape(s)
  return (s:gsub("&(#?%w+);", function(name)
    if entities[name] then return entities[name] end
    local n = tonumber(name:match("^#(%d+)$"))
    return n and utf8.char(n) or nil
  end))
end

local function screen_links(block_id)
  local area = { from = { tag = "active", x = 0, y = 0 } }
  local html, err = rex.block.call(terminal, "format", { block_id = block_id, format = "html", area = area })
  if html == nil then return nil, err end
  local text, err2 = rex.block.call(terminal, "format", { block_id = block_id, area = area, unwrap = true })
  if text == nil then return nil, err2 end

  local links, seen = {}, {}
  local function add(url, label)
    if seen[url] then return end
    seen[url] = true
    table.insert(links, { url = url, label = label })
  end

  -- Hyperlinks a program wrote with OSC 8, whose text can differ from the URL. Rex's HTML
  -- doesn't close <a> where the link text ends, so the label is the text up to the next tag.
  for href, label in html.content:gmatch('<a href="([^"]+)"[^>]*>([^<]*)') do
    href, label = unescape(href), unescape(label):match("^%s*(.-)%s*$")
    if href:match("^https?://") then add(href, (label ~= "" and label ~= href) and label or nil) end
  end
  -- URLs written out as plain text. The host must start with a letter or digit, which
  -- skips URLs a program cut short, such as "https://…".
  for url in text.content:gmatch("https?://%w[^%s<>\"'`]*") do
    add((url:gsub("[.,;:!?)%]}]+$", "")))
  end
  -- #1234 and !1234 at the start of a word, so URL fragments such as page#12 don't count.
  for prefix, number in ("\n" .. text.content):gmatch("[%s%(%[{\"'`,;:]([#!])(%d+)%f[%W]") do
    local kind = prefix == "#" and "pr" or "mr"
    add(kind .. ":" .. number, prefix .. number)
  end
  return links
end

local function review_url(block_id, kind, number)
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
    local url = args.url
    if url == nil then
      local links, err = screen_links(ctx.block_id)
      if links == nil then error(err, 0) end
      if #links == 0 then error("No links on screen", 0) end

      local items = {}
      for i = #links, 1, -1 do -- bottom of the screen first
        local l = links[i]
        local kind = l.url:match("^(%a%a):%d+$")
        if kind == "pr" then
          table.insert(items, { id = l.url, title = l.label, subtitle = "GitHub pull request", icon = "branch" })
        elseif kind == "mr" then
          table.insert(items, { id = l.url, title = l.label, subtitle = "GitLab merge request", icon = "branch" })
        else
          table.insert(items, { id = l.url, title = l.label or l.url, subtitle = l.label and l.url or nil, icon = "link" })
        end
      end
      url = rex.ui.pick{ title = "Open Link in Browser Split", items = items }
      if url == nil then return end
    end

    local kind, number = url:match("^(%a%a):(%d+)$")
    if kind ~= nil then
      local err
      url, err = review_url(ctx.block_id, kind, number)
      if url == nil then error(err, 0) end
    end

    local _, err = rex.session.new_split{
      anchor_id = ctx.block_id,
      direction = "horizontal",
      side      = "after",
      focus     = args.focus == true,
      layout    = rex.layout.block{
        flavor  = terminal .. ".shell",
        options = { command = { "terminal-browser", "open", url } },
      },
    }
    if err ~= nil then error(err, 0) end
  end,
}

rex.bind("cmd+o", "open_link_in_browser")
rex.bind("shift+cmd+o", "open_link_in_browser", { focus = true })

-- Pick text on the focused pane's screen, like tmux-fingers and tmux-thumbs: URLs, paths,
-- git SHAs, UUIDs, IP addresses, emails, hex colors and numbers of 4 digits or more.
-- shift+cmd+f copies the one you pick to the clipboard.
local path_chars = "[%w%.%-_@$~%[%]+]"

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

local function screen_matches(block_id)
  local text, err = rex.block.call(terminal, "format", {
    block_id = block_id,
    area     = { from = { tag = "active", x = 0, y = 0 } },
    unwrap   = true,
  })
  if text == nil then return nil, err end

  local matches, seen = {}, {}
  for line in text.content:gmatch("[^\n]+") do
    local diff_line = line:match("^%-%-%- ") or line:match("^%+%+%+ ") or line:match("^diff %-%-git ")
    for token in line:gmatch("[^%s\"'`<>()%[%]{}|,]+") do
      token = token:gsub("[.,;:!?]+$", "")
      local value, kind, icon = classify(token, diff_line)
      if value and not seen[value] then
        seen[value] = true
        table.insert(matches, { value = value, kind = kind, icon = icon })
      end
    end
  end
  return matches
end

rex.action{
  name     = "copy_from_screen",
  title    = "Copy from Screen",
  keywords = "fingers thumbs hints copy url path sha uuid ip",
  run      = function(ctx)
    local matches, err = screen_matches(ctx.block_id)
    if matches == nil then error(err, 0) end
    if #matches == 0 then error("Nothing to copy on screen", 0) end

    local items = {}
    for i = #matches, 1, -1 do -- bottom of the screen first
      local m = matches[i]
      table.insert(items, { id = m.value, detail = m.kind, icon = m.icon })
    end
    local value = rex.ui.pick{
      title = "Copy from Screen",
      items = items,
    }
    if value == nil then return end

    local r, cerr = rex.exec({ "pbcopy" }, { stdin = value })
    if r == nil then error(cerr, 0) end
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

    local _, err = rex.session.new_layer{
      bounds = { x = 0.1, y = 0.15, w = 0.8, h = 0.7 },
      focus  = true,
      layout = rex.layout.block{
        flavor  = terminal .. ".shell",
        options = { command = { "navi-rex", ctx.block_id }, cwd = cwd },
      },
    }
    if err ~= nil then error(err, 0) end
  end,
}

rex.bind("ctrl+space", "navi")
