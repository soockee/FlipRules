-- Share data: /flip export turns your price history (FlipRules' own observations: cheapest listing,
-- count listed, your sold-per-day estimate) and your writ drop counts into one text to copy; another
-- player pastes it into /flip import, which merges it. Nothing personal goes out: no earnings,
-- characters, recipes or own auctions. AHledger's figures stay out too: their own AHledger has them.
--
-- Text: FR1^<source>^<history>^<drops>^END (END shows the text arrived whole)
--   history = id:points/id:points  points = slot,min,n,lo,op;...  (slot as a step from the one
--   before, op x10, all numbers base 36, an empty field = none)
--   drops   = rule name=opens:id.count,id.count~...
-- Importing the same player's text again replaces their drop counts instead of adding them twice.

local _, ns = ...
local T, W = ns.Theme, ns.Widgets

local DIGITS = "0123456789abcdefghijklmnopqrstuvwxyz"
local function B36(n)
  if not n then return "" end
  n = math.floor(n + 0.5)
  if n == 0 then return "0" end
  local neg, s = n < 0, ""
  n = math.abs(n)
  while n > 0 do local d = n % 36; s = DIGITS:sub(d + 1, d + 1) .. s; n = (n - d) / 36 end
  return (neg and "-" or "") .. s
end
local function N36(s) if s and s ~= "" then return tonumber(s, 36) end end

-- Your own drop counts: the saved ones minus what imports added. Pure.
local function OwnStats(db)
  local out = {}
  for name, s in pairs(db.stats or {}) do
    local o = { opens = s.opens or 0, items = {} }
    for id, c in pairs(s.items or {}) do o.items[id] = c end
    for _, from in pairs(db.imported or {}) do
      local x = from[name]
      if x then
        o.opens = o.opens - (x.opens or 0)
        for id, c in pairs(x.items or {}) do o.items[id] = (o.items[id] or 0) - c end
      end
    end
    out[name] = o
  end
  return out
end

-- The export text of `db` (FlipRulesDB). source = who it comes from, so a re-import replaces. Pure.
function ns.ExportData(db, source)
  local items = {}
  local ids = {}
  for id in pairs(db.hist or {}) do ids[#ids + 1] = id end
  table.sort(ids)
  for _, id in ipairs(ids) do
    local slots = {}
    for k in pairs(db.hist[id]) do slots[#slots + 1] = k end
    table.sort(slots)
    local pts, prev = {}, 0
    for _, k in ipairs(slots) do
      local d = db.hist[id][k]
      if d.min or d.lo or d.n or d.op then
        pts[#pts + 1] = table.concat({ B36(k - prev), B36(d.min), B36(d.n), d.lo ~= d.min and B36(d.lo) or "", d.op and B36(d.op * 10) or "" }, ",")
        prev = k
      end
    end
    if #pts > 0 then items[#items + 1] = B36(id) .. ":" .. table.concat(pts, ";") end
  end
  local drops = {}
  local own = OwnStats(db)
  local names = {}
  for name in pairs(own) do names[#names + 1] = name end
  table.sort(names)
  for _, name in ipairs(names) do
    local o = own[name]
    if o.opens > 0 then
      local parts = {}
      for id, c in pairs(o.items) do if c > 0 then parts[#parts + 1] = B36(id) .. "." .. B36(c) end end
      drops[#drops + 1] = name:gsub("[%^~=:]", "") .. "=" .. B36(o.opens) .. ":" .. table.concat(parts, ",")
    end
  end
  -- a line break per item keeps the box readable; import drops line breaks
  return ("FR1^%s^%s^%s^END"):format(source or "", table.concat(items, "/\n"), table.concat(drops, "~"))
end

-- Merges an export text into `db`. Price points: yours win where both have one, the low is the
-- lower of both. Drop counts: added, replacing what the same source added before.
-- -> points added, rules merged; or nil, error. Pure.
function ns.ImportData(db, text)
  text = strtrim(((text or ""):gsub("%c", ""))) -- rule names keep their spaces
  if not text:find("^FR1%^") then
    return nil, ("that isn't a FlipRules export: it should start with FR1^, this starts with \"%s\"."):format(text:sub(1, 12))
  end
  if not text:find("%^END$") then
    return nil, ("the text is cut off: %d KB arrived without its end. Have it sent as a file (not in chat, which "
      .. "cuts long messages), made with FlipRules 0.2.3 or later, and paste it whole."):format(math.ceil(#text / 1024))
  end
  local source, hist, drops = text:match("^FR1%^([^%^]*)%^([^%^]*)%^([^%^]*)%^END$")
  if not source then return nil, "the text was changed on the way: make a new export and send it as a file." end
  if source ~= "" and source == db.uid then return nil, "that's your own export." end
  db.hist, db.stats, db.imported = db.hist or {}, db.stats or {}, db.imported or {}
  local added = 0
  for entry in hist:gmatch("[^/]+") do
    local id, pts = entry:match("^(%w+):(.*)$")
    id = N36(id)
    if id then
      local h = db.hist[id] or {}
      db.hist[id] = h
      local slot = 0
      for p in pts:gmatch("[^;]+") do
        local f = { strsplit(",", p) }
        slot = slot + (N36(f[1]) or 0)
        local min, n, lo, op = N36(f[2]), N36(f[3]), N36(f[4]) or N36(f[2]), N36(f[5])
        local d = h[slot]
        if not d then
          h[slot] = { min = min, n = n, lo = lo, op = op and op / 10, t = slot * 3600 }
          added = added + 1
        else
          if lo and (not d.lo or lo < d.lo) then d.lo = lo end
          if not d.op and op then d.op = op / 10 end
        end
      end
    end
  end
  local before = db.imported[source] or {}
  local now, rules = {}, 0
  for entry in drops:gmatch("[^~]+") do
    local name, opens, list = entry:match("^(.-)=(%w+):(.*)$")
    if name and db.stats then
      local x = { opens = N36(opens) or 0, items = {} }
      for pair in list:gmatch("[^,]+") do
        local id, c = pair:match("^(%w+)%.(%w+)$")
        if id then x.items[N36(id)] = N36(c) end
      end
      local s = db.stats[name] or { opens = 0, items = {} }
      db.stats[name] = s
      local old = before[name] or { opens = 0, items = {} }
      s.opens = s.opens + x.opens - old.opens
      for id, c in pairs(x.items) do s.items[id] = (s.items[id] or 0) + c end
      for id, c in pairs(old.items) do s.items[id] = (s.items[id] or 0) - c end
      now[name] = x
      rules = rules + 1
    end
  end
  if source ~= "" then db.imported[source] = now end
  return added, rules
end

---------------------------------------------------------------- the copy / paste box

local box
local function Box()
  if box then return box end
  box = CreateFrame("Frame", "FlipRulesShare", UIParent)
  box:SetSize(560, 360)
  box:SetPoint("CENTER")
  box:SetFrameStrata("DIALOG")
  box:SetClampedToScreen(true)
  T.Fill(box, "window")
  T.Border(box, "borderLit")
  box:EnableMouse(true)
  box:SetMovable(true)
  box:RegisterForDrag("LeftButton")
  box:SetScript("OnDragStart", box.StartMoving)
  box:SetScript("OnDragStop", box.StopMovingOrSizing)
  tinsert(UISpecialFrames, "FlipRulesShare")
  box.title = T.Label(box, "normal", "heading")
  box.title:SetPoint("TOPLEFT", T.PAD, -T.PAD)
  box.note = T.Label(box, "small", "muted")
  box.note:SetPoint("TOPLEFT", T.PAD, -32); box.note:SetPoint("TOPRIGHT", -T.PAD, -32)
  box.note:SetWordWrap(true)
  local scroll = CreateFrame("ScrollFrame", nil, box, "UIPanelScrollFrameTemplate")
  scroll:SetPoint("TOPLEFT", T.PAD, -64)
  scroll:SetPoint("BOTTOMRIGHT", -30, 44)
  T.Fill(scroll, "rowAlt")
  box.edit = CreateFrame("EditBox", nil, scroll)
  box.edit:SetMultiLine(true)
  box.edit:SetAutoFocus(false)
  box.edit:SetFont(T.FONT, T.sizes.small, "")
  box.edit:SetTextColor(T.Unpack("text"))
  box.edit:SetWidth(500)
  box.edit:SetMaxLetters(0) -- no limit: an export is a few hundred KB
  if box.edit.SetMaxBytes then box.edit:SetMaxBytes(0) end
  box.edit:SetScript("OnEscapePressed", function() box:Hide() end)
  scroll:SetScrollChild(box.edit)
  box.go = W.Button(box, "Import", function()
    local added, rules = ns.ImportData(FlipRulesDB, box.edit:GetText())
    if not added then return ns.Say("import: " .. rules) end
    ns.Say(("imported %d price points and the drop counts of %d writ flips."):format(added, rules))
    box:Hide()
    ns.RefreshAll()
  end, { width = 100, primary = true })
  box.go:SetPoint("BOTTOMRIGHT", -T.PAD, T.PAD)
  local close = W.Button(box, "Close", function() box:Hide() end, { width = 80 })
  close:SetPoint("RIGHT", box.go, "LEFT", -T.GAP, 0)
  return box
end

function ns.ShowExport()
  local b = Box()
  if not FlipRulesDB.uid then FlipRulesDB.uid = B36(time()) .. B36(math.random(36 ^ 4)) end
  local text = ns.ExportData(FlipRulesDB, FlipRulesDB.uid)
  b.title:SetText("Export your price history and drop counts")
  b.note:SetText(("%d KB. Press Ctrl+C to copy, then send it to the other player as a file (a .txt or pastebin; chat cuts it). It ends with ^END: check that the copy does too. "
    .. "Your earnings, characters, recipes and auctions are not in it."):format(math.ceil(#text / 1024)))
  b.go:Hide()
  b:Show()
  b.edit:SetText(text)
  b.edit:SetFocus()
  b.edit:HighlightText()
end

function ns.ShowImport()
  local b = Box()
  b.title:SetText("Import another player's FlipRules data")
  b.note:SetText("Paste their export (Ctrl+V) and press Import. Prices only help if you trade on the same auction house "
    .. "(realm and faction); drop counts help everyone. Importing the same player again replaces their drop counts.")
  b.go:Show()
  b:Show()
  b.edit:SetText("")
  b.edit:SetFocus()
end
