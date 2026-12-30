rex.bind("shift+cmd+r", "client.tab.rename")

-- Two pickers for what's on the focused pane's screen, bottom of the screen first:
--   cmd+o opens a link in terminal-browser in a split; shift+cmd+o opens it outside Rex, in
--   the default browser.
--   shift+cmd+f copies text, like tmux-fingers and tmux-thumbs: URLs, paths, git SHAs,
--   UUIDs, IP addresses, emails, hex colors and numbers of 4 digits or more.
-- In both, #1234 is a GitHub pull request and !1234 a GitLab merge request. Its URL is
-- looked up with gh or glab in the pane's directory.
-- Both also find the patterns in patterns.local.lua, which git ignores. See load_patterns.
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
  if pr then return "rex:pr:" .. pr, "Pull request", "branch" end
  local mr = token:match("^!(%d+)$")
  if mr then return "rex:mr:" .. mr, "Merge request", "branch" end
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

-- Extra patterns from patterns.local.lua beside this file, if it exists. It returns a list of:
--   pattern  a Lua pattern, matched anywhere in a line
--   kind     label shown in the picker
--   icon     picker icon (optional, default "tag")
--   url      URL for the match (optional), where %0 is the whole match, %1 the first capture
--            and %% a percent sign. With one, cmd+o opens it and shift+cmd+f offers it as well
--            as the text. Matched text goes in as it is, without URL encoding.
-- Loaded by path because require caches and reads the dot in the name as a directory.
local patterns_path = package.path:match("^[^?;]*") .. "patterns.local.lua"

-- line:find for entry i of patterns.local.lua: { from, to, captures... }, empty for no match.
-- Lua reads a pattern only as far as it matches, so a malformed one can fail here after it
-- loaded. The error then says which entry it is.
local function find_local(i, p, line, init)
  local found = { pcall(string.find, line, p.pattern, init) }
  if not table.remove(found, 1) then
    error(patterns_path .. ": entry " .. i .. ": " .. tostring(found[1]), 0)
  end
  return found
end

local function load_patterns()
  local file = io.open(patterns_path)
  if file == nil then return {} end
  file:close()
  local patterns = dofile(patterns_path)
  if type(patterns) ~= "table" then error(patterns_path .. " must return a list of patterns", 0) end
  for i, p in ipairs(patterns) do
    if type(p) ~= "table" or type(p.pattern) ~= "string" or type(p.kind) ~= "string" then
      error(patterns_path .. ": entry " .. i .. " needs a pattern and a kind", 0)
    end
    if p.url ~= nil and type(p.url) ~= "string" then
      error(patterns_path .. ": entry " .. i .. " has a url that isn't a string", 0)
    end
    find_local(i, p, "", 1)
  end
  return patterns
end

local local_patterns = load_patterns()

-- Fills in a url template from what find_local found. A % that names no capture stays as it is.
local function fill_url(template, text, found)
  return (template:gsub("%%([%d%%])", function(c)
    if c == "%" then return "%" end
    if c == "0" then return text end
    local capture = found[tonumber(c) + 2]
    return capture and tostring(capture)
  end))
end

-- Everything classify and patterns.local.lua recognize on screen, top to bottom, each once.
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
        seen[id] = { id = id, title = (id:gsub("^rex:pr:", "#"):gsub("^rex:mr:", "!")), kind = kind, icon = icon,
          link = kind == "URL" or kind == "Pull request" or kind == "Merge request" }
        table.insert(matches, seen[id])
      end
    end
    for i, p in ipairs(local_patterns) do
      local found = find_local(i, p, line, 1)
      while found[1] do
        local from, to = found[1], found[2]
        local text = line:sub(from, to)
        -- rex.ui.pick refuses text that starts or ends inside a UTF-8 character.
        local cut = text:find("^[\128-\191]") or line:find("^[\128-\191]", to + 1)
        if to >= from and not cut then
          local url = p.url and fill_url(p.url, text, found)
          local m = seen[text]
          if m == nil then
            seen[text] = { id = text, title = text, kind = p.kind, icon = p.icon or "tag", url = url }
            table.insert(matches, seen[text])
          elseif url and not m.url then
            -- classify knew the text as something else, such as a number.
            m.kind, m.icon, m.url = p.kind, p.icon or "tag", url
          end
        end
        local init = math.max(from, to) + 1
        -- Past the end, find would match empty text there forever. ^ would match at init.
        if init > #line or p.pattern:sub(1, 1) == "^" then break end
        found = find_local(i, p, line, init)
      end
    end
  end
  return matches
end

local entities = { amp = "&", quot = '"', ["#39"] = "'", lt = "<", gt = ">", nbsp = " " }

-- Rex's Lua 5.1 has no utf8 library. Returns nil for a number that isn't a character.
local function utf8_char(n)
  if n == 0 or n > 0x10FFFF or (n >= 0xD800 and n <= 0xDFFF) then return nil end
  if n < 0x80 then return string.char(n) end
  local tail = ""
  local limit = 0x40
  repeat
    tail = string.char(0x80 + n % 0x40) .. tail
    n = math.floor(n / 0x40)
    limit = limit / 2
  until n < limit
  return string.char(0x100 - limit * 2 + n) .. tail
end

local function unescape(s)
  return (s:gsub("&(#?%w+);", function(name)
    if entities[name] then return entities[name] end
    local n = tonumber(name:match("^#(%d+)$"))
    return n and utf8_char(n)
  end))
end

-- Links on screen: hyperlinks a program wrote with OSC 8, whose text can differ from
-- the URL, then the URLs, pull requests, merge requests and local patterns with a URL
-- that screen_matches finds.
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
    if m.url then
      if not seen[m.url] then
        seen[m.url] = true
        table.insert(links, { id = m.url, title = m.title, subtitle = m.url, kind = m.kind, icon = m.icon })
      end
    elseif m.link and not seen[m.id] then
      seen[m.id] = true
      table.insert(links, m)
    end
  end
  return links
end

-- What's on screen to copy: each match, and under it the URL of a local pattern that has one.
local function screen_copies(block_id)
  local matches, err = screen_matches(block_id)
  if matches == nil then return nil, err end

  local copies, seen = {}, {}
  for _, m in ipairs(matches) do seen[m.id] = true end
  for _, m in ipairs(matches) do
    -- The URL goes first because pick reverses the list.
    if m.url and not seen[m.url] then
      seen[m.url] = true
      table.insert(copies, { id = m.url, title = m.url, kind = m.kind .. " URL", icon = "link" })
    end
    table.insert(copies, m)
  end
  return copies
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

-- The URL of a rex:pr:1234 or rex:mr:1234 id, from gh or glab; any other id as it is.
local function resolve(block_id, id)
  local kind, number = id:match("^rex:([pm]r):(%d+)$")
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

rex.action{
  name     = "open_link_outside",
  title    = "Open Link in Default Browser",
  keywords = "url link external web",
  run      = function(ctx)
    local id = pick("Open Link in Default Browser", must(screen_links(ctx.block_id)), "No links on screen")
    if id == nil then return end
    rex.client.queue("client.url.open", { url = must(resolve(ctx.block_id, id)) })
  end,
}

rex.bind("shift+cmd+o", "open_link_outside")

rex.action{
  name     = "copy_from_screen",
  title    = "Copy from Screen",
  keywords = "fingers thumbs hints copy url path sha uuid ip",
  run      = function(ctx)
    local id = pick("Copy from Screen", must(screen_copies(ctx.block_id)), "Nothing to copy on screen")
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
