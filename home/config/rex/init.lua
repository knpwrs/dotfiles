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
