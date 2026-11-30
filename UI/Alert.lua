-- Chat alerts (was the LeatherAlert addon): a sound and a popup when someone in chat asks for
-- something the character you're logged in as can craft, by the recipes saved from its own
-- profession windows. Whisper, send your offer, or dismiss. Settings in FlipRulesDB.alert.

local _, ns = ...
local T, W = ns.Theme, ns.Widgets

local DEFAULTS = {
  enabled = true,
  auto = false, -- whisper the offer right away (never to a whisper)
  msg = "Hi! I can craft %s for you. Bring mats and I'll make it.",
  cooldown = 300, -- seconds before the same player can alert again
}
-- A message must contain one of these to count as a request (lowercase, whole words), unless it links the item.
local REQUEST_WORDS = { "lf", "lfw", "wtb", "need", "needs", "anyone", "any", "craft", "crafter", "make", "looking",
  "can someone", "who can", "lw", "leatherworker", "leatherworking", "bs", "blacksmith", "blacksmithing",
  "alch", "alchemist", "alchemy", "engi", "engineer", "engineering" }
local CHAT_EVENTS = { "CHAT_MSG_CHANNEL", "CHAT_MSG_SAY", "CHAT_MSG_YELL", "CHAT_MSG_GUILD", "CHAT_MSG_WHISPER",
  "CHAT_MSG_PARTY", "CHAT_MSG_PARTY_LEADER", "CHAT_MSG_RAID", "CHAT_MSG_RAID_LEADER" }
local SOUND = SOUNDKIT and SOUNDKIT.RAID_WARNING or 8959

local lastAlert = {}

function ns.AlertDB()
  FlipRulesDB.alert = FlipRulesDB.alert or {}
  for k, v in pairs(DEFAULTS) do if FlipRulesDB.alert[k] == nil then FlipRulesDB.alert[k] = v end end
  return FlipRulesDB.alert
end

-- What this character can craft: lowercase name -> { name, prof }, from its own saved recipes only.
function ns.MyCrafts(prof, me)
  local out = {}
  for key, byChar in pairs(prof or {}) do
    local mine = byChar[me]
    for _, rc in ipairs(mine and mine.recipes or {}) do
      if rc.name and (ns.PROFS[key] and ns.PROFS[key].flips) then out[rc.name:lower()] = { name = rc.name, prof = key } end
    end
  end
  return out
end

local function HasRequestWord(text)
  for _, w in ipairs(REQUEST_WORDS) do
    if text:find("%f[%w]" .. w .. "%f[%W]") then return true end
  end
end

-- The craft a chat message asks for, from `crafts` (see ns.MyCrafts), or nil. Linked items count
-- without a request word; a plain name needs one and at least 6 letters. Pure.
function ns.FindRequest(msg, crafts)
  local text = msg:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""):gsub("|H.-|h", ""):gsub("|h", ""):lower()
  for linked in text:gmatch("%[(.-)%]") do
    if crafts[linked] then return crafts[linked] end
  end
  if not HasRequestWord(text) then return end
  local best
  for lower in pairs(crafts) do
    -- shortcut: plain substring; abbreviations like "mgb" won't match, add aliases if needed
    if #lower >= 6 and text:find(lower, 1, true) and (not best or #lower > #best) then best = lower end
  end
  return best and crafts[best]
end

local function SendWhisper(text, target)
  if C_ChatInfo and C_ChatInfo.SendChatMessage then C_ChatInfo.SendChatMessage(text, "WHISPER", nil, target)
  else SendChatMessage(text, "WHISPER", nil, target) end
end

-- Forever names are "First Last"; "/w First Last" would whisper "First", so use SendTell.
local function OpenWhisper(target)
  if ChatFrameUtil and ChatFrameUtil.SendTell then ChatFrameUtil.SendTell(target)
  elseif ChatFrame_SendTell then ChatFrame_SendTell(target)
  else ChatFrame_OpenChat("/w " .. target .. " ") end
end

local function MyName()
  local name, surname = (UnitNameUnmodified or UnitName)("player")
  return (surname and surname ~= "") and (name .. " " .. surname) or name
end
local function IsMe(sender)
  local short = Ambiguate(sender, "short")
  return short == MyName() or short == UnitName("player")
end

---------------------------------------------------------------- popup

local popup = CreateFrame("Frame", "FlipRulesAlert", UIParent)
popup:SetSize(400, 126)
popup:SetPoint("TOP", 0, -160)
popup:SetFrameStrata("DIALOG")
popup:SetClampedToScreen(true)
T.Fill(popup, "window")
T.Border(popup, "borderLit")
popup:SetMovable(true)
popup:EnableMouse(true)
popup:RegisterForDrag("LeftButton")
popup:SetScript("OnDragStart", popup.StartMoving)
popup:SetScript("OnDragStop", popup.StopMovingOrSizing)
popup:Hide()
popup.title = T.Label(popup, "normal", "heading")
popup.title:SetPoint("TOPLEFT", T.PAD, -T.PAD); popup.title:SetPoint("TOPRIGHT", -T.PAD, -T.PAD)
popup.body = T.Label(popup, "small", "text")
popup.body:SetPoint("TOPLEFT", T.PAD, -34); popup.body:SetPoint("TOPRIGHT", -T.PAD, -34)
popup.body:SetWordWrap(true)
popup.body:SetMaxLines(3)

local whisper = W.Button(popup, "Whisper", function() OpenWhisper(popup.sender); popup:Hide() end, { width = 110 })
popup.send = W.Button(popup, "Send offer", function()
  SendWhisper(ns.AlertDB().msg:format(popup.craft), popup.sender)
  popup:Hide()
end, { width = 110, primary = true })
local dismiss = W.Button(popup, "Dismiss", function() popup:Hide() end, { width = 110 })
popup.send:SetPoint("BOTTOM", 0, T.PAD)
whisper:SetPoint("RIGHT", popup.send, "LEFT", -T.GAP, 0)
dismiss:SetPoint("LEFT", popup.send, "RIGHT", T.GAP, 0)

local function Alert(sender, craft, msg, autoSent)
  popup.sender, popup.craft = sender, craft.name
  popup.title:SetText(("%s wants %s |cff999999(%s)|r"):format(Ambiguate(sender, "none"), craft.name, craft.prof:lower()))
  popup.body:SetText(msg)
  popup.send:SetEnabled(not autoSent)
  popup.send:SetLabel(autoSent and "Offer sent" or "Send offer")
  popup:Show()
  PlaySound(SOUND, "Master")
  if FlashClientIcon then FlashClientIcon() end
end

---------------------------------------------------------------- chat

local f = CreateFrame("Frame")
for _, e in ipairs(CHAT_EVENTS) do pcall(f.RegisterEvent, f, e) end -- event names differ between clients
f:SetScript("OnEvent", function(_, event, msg, sender)
  if not FlipRulesDB or not FlipRulesDB.prof or not msg or not sender then return end
  if issecretvalue and (issecretvalue(msg) or issecretvalue(sender)) then return end -- restricted chat
  local db = ns.AlertDB()
  if not db.enabled or IsMe(sender) then return end
  local craft = ns.FindRequest(msg, ns.MyCrafts(FlipRulesDB.prof, UnitName("player")))
  if not craft then return end
  local now = GetTime()
  if lastAlert[sender] and now - lastAlert[sender] < db.cooldown then return end
  lastAlert[sender] = now
  local autoSent = db.auto and event ~= "CHAT_MSG_WHISPER"
  if autoSent then SendWhisper(db.msg:format(craft.name), sender) end
  Alert(sender, craft, msg, autoSent)
end)

-- /flip alert ...: on, off, auto, msg <text with %s>, cd <seconds>, test, list
function ns.AlertCommand(input)
  local db = ns.AlertDB()
  local cmd, rest = (input or ""):match("^(%S*)%s*(.-)$")
  cmd = cmd:lower()
  if cmd == "on" or cmd == "off" then
    db.enabled = cmd == "on"; ns.Say("chat alerts " .. cmd)
  elseif cmd == "auto" then
    db.auto = not db.auto; ns.Say("auto-whisper " .. (db.auto and "on" or "off"))
  elseif cmd == "msg" and rest ~= "" then
    if not rest:find("%%s") then return ns.Say("the offer must contain %s (replaced by the item name).") end
    db.msg = rest; ns.Say("offer: " .. rest)
  elseif cmd == "cd" and tonumber(rest) then
    db.cooldown = tonumber(rest); ns.Say("per-player cooldown: " .. rest .. " s")
  elseif cmd == "test" or cmd == "list" then
    local crafts, names = ns.MyCrafts(FlipRulesDB.prof, UnitName("player")), {}
    for _, c in pairs(crafts) do names[#names + 1] = c.name end
    table.sort(names)
    if #names == 0 then return ns.Say("no recipes saved for this character: open its profession window once.") end
    if cmd == "test" then return Alert(MyName(), crafts[names[1]:lower()], "WTB " .. names[1] .. " anyone?", false) end
    ns.Say(#names .. " crafts alert on this character: " .. table.concat(names, ", "))
  else
    ns.Say(("chat alerts: on/off (now %s), auto (now %s), msg <text with %%s>, cd <seconds> (now %d), test, list"):format(
      db.enabled and "on" or "off", db.auto and "on" or "off", db.cooldown))
  end
end
