--[[ Engineering: what the game can't tell FlipRules about the crafts.
  The recipes themselves come from your crafter's Engineering window: open it once and every learned
  recipe becomes a craft flip. Here: which Craftsman's Writ asks for which product (writ link), and
  reagents always bought at a vendor. Writ links from LibForeverData quest objectives, vendor prices
  from CraftersJournal (2026-12).
]]

local R = FlipRules

-- product, writ tier, writ
R.WritLink(5507, "Journeyman", 264029) -- Ornate Spyglass
R.WritLink(4384, "Journeyman", 264030) -- Explosive Sheep
R.WritLink(4383, "Journeyman", 264031) -- Moonsight Rifle
R.WritLink(4381, "Journeyman", 264032) -- Minor Recombobulator
R.WritLink(6712, "Journeyman", 264033) -- Practice Lock
R.WritLink(4373, "Journeyman", 264034) -- Shadow Goggles
R.WritLink(7506, "Journeyman", 264035) -- Gnomish Universal Remote
R.WritLink(4380, "Journeyman", 264036) -- Big Bronze Bomb
R.WritLink(8069, "Journeyman", 264037) -- Crafted Solid Shot (asks for 200)
R.WritLink(4396, "Expert", 264080) -- Mechanical Dragonling
R.WritLink(4392, "Expert", 264081) -- Advanced Target Dummy
R.WritLink(4393, "Expert", 264082) -- Craftsman's Monocle
R.WritLink(4395, "Expert", 264083) -- Goblin Land Mine
R.WritLink(10501, "Expert", 264084) -- Catseye Ultra Goggles
R.WritLink(10560, "Expert", 264085) -- Unstable Trigger
R.WritLink(4852, "Expert", 264086) -- Flash Bomb
R.WritLink(10500, "Expert", 264087) -- Fire Goggles
R.WritLink(10514, "Expert", 264088) -- Mithril Frag Bomb
R.WritLink(10498, "Expert", 264089) -- Gyromatic Micro-Adjuster
R.WritLink(11590, "Expert", 264090) -- Mechanical Repair Kit
R.WritLink(16005, "Expert", 264091) -- Dark Iron Bomb
R.WritLink(16023, "Artisan", 264134) -- Masterwork Target Dummy
R.WritLink(10504, "Artisan", 264135) -- Green Lens
R.WritLink(15996, "Artisan", 264136) -- Lifelike Mechanical Toad
R.WritLink(18645, "Artisan", 264137) -- Gnomish Alarm-O-Bot
R.WritLink(18587, "Artisan", 264138) -- Goblin Jumper Cables XL
R.WritLink(18232, "Artisan", 264139) -- Field Repair Bot 74A
R.WritLink(18631, "Artisan", 264140) -- Truesilver Transformer
R.WritLink(10548, "Artisan", 264141) -- Sniper Scope
R.WritLink(21277, "Artisan", 264142) -- Tranquil Mechanical Yeti

-- Vendor reagents (copper each): Refreshing Spring Water, Weak Flux, Razor Arrow, Bronze Tube, Gyrochronatom,
-- Wooden Stock, Heavy Stock, Nightcrawlers, Demonic Figurine.
R.Vendor{ [159] = 5, [2880] = 100, [3030] = 2, [4371] = 800, [4389] = 3000, [4399] = 200, [4400] = 2000, [6530] = 100, [16583] = 10000 }
