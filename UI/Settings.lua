-- Settings tab: every setting FlipRules has, in one place.

local _, ns = ...
local T, W, UI = ns.Theme, ns.Widgets, ns.UI

local function Section(p, y, title, note, x)
  local h = T.Label(p, "normal", "heading")
  h:SetPoint("TOPLEFT", x or 0, y)
  h:SetText(title)
  if note then
    local n = T.Label(p, "small", "muted")
    n:SetPoint("TOPLEFT", x or 0, y - 18); n:SetWidth(x and 440 or 620)
    n:SetWordWrap(true)
    n:SetText(note)
  end
end

local function Build(p)
  Section(p, 0, "Value results at", "What a flip's results are worth in the list and the details. The verdict always uses Safe.")
  local keys = {}
  for _, k in ipairs({ "now", "7d", "safe" }) do
    local help = ns.BASIS_HELP[k]
    keys[#keys + 1] = { k, help[1], { help[1], help[2] } }
  end
  p.basis = W.Segmented(p, keys, function() return ns.Basis() end, function(k) FlipRulesDB.basis = k; ns.RefreshAll() end, 90)
  p.basis:SetPoint("TOPLEFT", 0, -40)

  Section(p, -80, "Mail between", "Your two characters: mail goes to the one you aren't logged in as, and the Send Mail form fills it in.")
  p.mailA = W.Input(p, { width = 180 }, function(text) FlipRulesDB.mailA = strtrim(text) end)
  p.mailA:SetPoint("TOPLEFT", 0, -120)
  local and_ = T.Label(p, "small", "muted")
  and_:SetPoint("LEFT", p.mailA, "RIGHT", 8, 0)
  and_:SetText("and")
  p.mailB = W.Input(p, { width = 180 }, function(text) FlipRulesDB.mailB = strtrim(text) end)
  p.mailB:SetPoint("LEFT", and_, "RIGHT", 8, 0)

  Section(p, -160, "Writ crafts", "A writ craft needs a camp station, which is used up when placed; its cost is spread over this many crafts.")
  local label = T.Label(p, "small", "text")
  label:SetPoint("TOPLEFT", 0, -202)
  label:SetText("Crafts per station")
  p.per = W.Input(p, { width = 60, numeric = true }, function(text)
    FlipRulesDB.craftsPerStation = math.max(1, tonumber(text) or 10)
    ns.RefreshAll()
  end)
  p.per:SetPoint("LEFT", label, "RIGHT", 10, 0)
  p.shop = W.Check(p, "Put the station on the Auctionator shopping list too", function() return FlipRulesDB.shopStation end,
    function(v) FlipRulesDB.shopStation = v and true or false end)
  p.shop:SetPoint("TOPLEFT", 0, -230)

  Section(p, -270, "Window")
  p.withAH = W.Check(p, "Open and close FlipRules with the auction house", function() return FlipRulesDB.withAH end,
    function(v) FlipRulesDB.withAH = v and true or false end)
  p.withAH:SetPoint("TOPLEFT", 0, -292)

  Section(p, -330, "Scanning")
  p.scan = T.Label(p, "small", "text")
  p.scan:SetPoint("TOPLEFT", 0, -352); p.scan:SetWidth(620)
  p.scan:SetWordWrap(true)
  local why = T.Label(p, "small", "muted")
  why:SetPoint("TOPLEFT", 0, -372); why:SetWidth(620)
  why:SetWordWrap(true)
  why:SetText("FlipRules scans the whole auction house when you open it, at most every 15 minutes. AHledger's own "
    .. "auto-scan has to be off for that (/ahl auto off); its downloaded price file is still read for sold per day.")

  -- right column: chat alerts
  local X = 680
  Section(p, 0, "Chat alerts", "A sound and a popup when someone in chat asks for something this character can craft "
    .. "(the recipes saved from its own profession windows).", X)
  p.alertOn = W.Check(p, "Alert me", function() return ns.AlertDB().enabled end, function(v) ns.AlertDB().enabled = v and true or false end)
  p.alertOn:SetPoint("TOPLEFT", X, -58)
  p.alertAuto = W.Check(p, "Whisper the offer right away (never in reply to a whisper)", function() return ns.AlertDB().auto end,
    function(v) ns.AlertDB().auto = v and true or false end)
  p.alertAuto:SetPoint("TOPLEFT", X, -82)
  local offer = T.Label(p, "small", "text")
  offer:SetPoint("TOPLEFT", X, -112)
  offer:SetText("Offer (%s = the item)")
  p.alertMsg = W.Input(p, { width = 440 }, function(text)
    if text:find("%%s") then ns.AlertDB().msg = text else ns.Say("the offer must contain %s (replaced by the item name).") end
    ns.RefreshAll()
  end)
  p.alertMsg:SetPoint("TOPLEFT", X, -128)
  local cd = T.Label(p, "small", "text")
  cd:SetPoint("TOPLEFT", X, -160)
  cd:SetText("Same player again after (seconds)")
  p.alertCd = W.Input(p, { width = 60, numeric = true }, function(text) ns.AlertDB().cooldown = tonumber(text) or 300 end)
  p.alertCd:SetPoint("LEFT", cd, "RIGHT", 10, 0)
  Section(p, -240, "Share data", "Your price history and writ drop counts as a text another player imports "
    .. "(/flip export, /flip import). Nothing personal is in it.", X)
  local export = W.Button(p, "Export...", ns.ShowExport, { width = 90 })
  export:SetPoint("TOPLEFT", X, -300)
  local import = W.Button(p, "Import...", ns.ShowImport, { width = 90 })
  import:SetPoint("LEFT", export, "RIGHT", T.GAP, 0)
  local test = W.Button(p, "Test", function() ns.AlertCommand("test") end, { width = 70 })
  test:SetPoint("TOPLEFT", X, -190)
  local list = W.Button(p, "List crafts", function() ns.AlertCommand("list") end, { width = 90 })
  list:SetPoint("LEFT", test, "RIGHT", T.GAP, 0)
end

local function Refresh(p)
  p.basis:Refresh()
  if not p.mailA:HasFocus() then p.mailA:SetText(FlipRulesDB.mailA or "") end
  if not p.mailB:HasFocus() then p.mailB:SetText(FlipRulesDB.mailB or "") end
  if not p.per:HasFocus() then p.per:SetText(tostring(FlipRulesDB.craftsPerStation or 10)) end
  p.shop:Refresh()
  p.withAH:Refresh()
  p.scan:SetText(ns.ScanStatus())
  p.alertOn:Refresh()
  p.alertAuto:Refresh()
  if not p.alertMsg:HasFocus() then p.alertMsg:SetText(ns.AlertDB().msg) end
  if not p.alertCd:HasFocus() then p.alertCd:SetText(tostring(ns.AlertDB().cooldown)) end
end

UI.AddTab("settings", Build, Refresh)
