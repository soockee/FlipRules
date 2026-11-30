--[[ Alchemy: what the game can't tell FlipRules about the crafts.
  The recipes themselves come from your crafter's Alchemy window: open it once and every learned
  recipe becomes a craft flip. Here: which Craftsman's Writ asks for which product (writ link), and
  reagents always bought at a vendor. Writ links from LibForeverData quest objectives, vendor prices
  from CraftersJournal (2026-12).
]]

local R = FlipRules

-- product, writ tier, writ
R.WritLink(3391, "Journeyman", 264011) -- Elixir of Ogre's Strength
R.WritLink(3383, "Journeyman", 264012) -- Elixir of Wisdom
R.WritLink(3385, "Journeyman", 264013) -- Lesser Mana Potion
R.WritLink(6048, "Journeyman", 264014) -- Shadow Protection Potion
R.WritLink(5634, "Journeyman", 264015) -- Free Action Potion
R.WritLink(3390, "Journeyman", 264016) -- Elixir of Lesser Agility
R.WritLink(3388, "Journeyman", 264017) -- Lesser Troll's Blood Elixir
R.WritLink(8951, "Journeyman", 264018) -- Elixir of Defense
R.WritLink(5996, "Journeyman", 264019) -- Draught of Water Breathing
R.WritLink(6050, "Expert", 264056) -- Frost Protection Potion
R.WritLink(3823, "Expert", 264057) -- Lesser Invisibility Potion
R.WritLink(4623, "Expert", 264058) -- Lesser Stoneshield Potion
R.WritLink(6052, "Expert", 264059) -- Nature Protection Potion
R.WritLink(10592, "Expert", 264060) -- Catseye Draught
R.WritLink(5633, "Expert", 264061) -- Great Rage Potion
R.WritLink(3827, "Expert", 264062) -- Mana Potion
R.WritLink(6049, "Expert", 264063) -- Fire Protection Potion
R.WritLink(3824, "Expert", 264064) -- Shadow Oil
R.WritLink(9061, "Expert", 264065) -- Goblin Rocket Fuel
R.WritLink(8949, "Expert", 264066) -- Elixir of Agility
R.WritLink(9144, "Expert", 264067) -- Wildvine Potion
R.WritLink(9224, "Artisan", 264116) -- Potion of Demonslaying
R.WritLink(12190, "Artisan", 264117) -- Dreamless Sleep Potion
R.WritLink(13457, "Artisan", 264118) -- Greater Fire Protection Potion
R.WritLink(9233, "Artisan", 264119) -- Draught of Detect Demon
R.WritLink(9088, "Artisan", 264120) -- Gift of Arthas
R.WritLink(13513, "Artisan", 264121) -- Flask of Chromatic Resistance
R.WritLink(3387, "Artisan", 264122) -- Limited Invulnerability Potion
R.WritLink(18253, "Artisan", 264123) -- Major Rejuvenation Potion
R.WritLink(246948, "Artisan", 264124) -- Distilled Firewater

-- Vendor reagents (copper each): Empty Vial, Leaded Vial, Purple Dye, Crystal Vial, Imbued Vial.
R.Vendor{ [3371] = 4, [3372] = 40, [4342] = 2500, [8925] = 500, [18256] = 6000 }
