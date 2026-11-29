--[[ Blacksmithing: what the game can't tell FlipRules about the crafts.
  The recipes themselves come from your crafter's Blacksmithing window (and the bars from the
  Mining window's smelting): open it once and every learned recipe becomes a craft flip.
  Here: which Craftsman's Writ asks for which product (writ link), and reagents always bought at a
  vendor. Writ links from LibForeverData quest objectives, vendor prices from CraftersJournal (2026-11).
  shortcut: no stations yet, the station each tier needs isn't known; add R.Station and the 4th
  WritLink argument once checked in game (candidates: Anvil 279988, Sharpening Wheel 279944,
  Master Forge 279955, Molten Foundry 279952, Arcane Forge 279987).
]]

local R = FlipRules

-- product, writ tier, writ, station
R.WritLink(5540, "Journeyman", 264020) -- Pearl-handled Dagger
R.WritLink(11128, "Journeyman", 264021) -- Golden Rod
R.WritLink(5541, "Journeyman", 264022) -- Iridescent Hammer
R.WritLink(15869, "Journeyman", 264023) -- Silver Skeleton Key
R.WritLink(3491, "Journeyman", 264024) -- Heavy Bronze Mace
R.WritLink(2865, "Journeyman", 264025) -- Rough Bronze Leggings
R.WritLink(3485, "Journeyman", 264026) -- Green Iron Gauntlets
R.WritLink(3848, "Journeyman", 264027) -- Big Bronze Knife
R.WritLink(3484, "Journeyman", 264028) -- Green Iron Boots
R.WritLink(7922, "Expert", 264068) -- Steel Plate Helm
R.WritLink(9060, "Expert", 264069) -- Inlaid Mithril Cylinder
R.WritLink(6041, "Expert", 264070) -- Steel Weapon Chain
R.WritLink(7928, "Expert", 264071) -- Ornate Mithril Shoulder
R.WritLink(7942, "Expert", 264072) -- Blue Glittering Axe
R.WritLink(3853, "Expert", 264073) -- Moonsteel Broadsword
R.WritLink(3837, "Expert", 264074) -- Golden Scale Coif
R.WritLink(7964, "Expert", 264075) -- Solid Sharpening Stone
R.WritLink(7943, "Expert", 264076) -- Wicked Mithril Blade
R.WritLink(11144, "Expert", 264077) -- Truesilver Rod
R.WritLink(9366, "Expert", 264078) -- Golden Scale Gauntlets
R.WritLink(7941, "Expert", 264079) -- Heavy Mithril Axe
R.WritLink(12417, "Artisan", 264125) -- Radiant Circlet
R.WritLink(12416, "Artisan", 264126) -- Radiant Belt
R.WritLink(7929, "Artisan", 264127) -- Orcish War Leggings
R.WritLink(7969, "Artisan", 264128) -- Mithril Spurs
R.WritLink(12422, "Artisan", 264129) -- Imperial Plate Chest
R.WritLink(20549, "Artisan", 264130) -- Darkrune Gauntlets
R.WritLink(12775, "Artisan", 264131) -- Huge Thorium Battleaxe
R.WritLink(15872, "Artisan", 264132) -- Arcanite Skeleton Key
R.WritLink(7947, "Artisan", 264133) -- Ebon Shiv

-- Vendor reagents (copper each): Coarse Thread, Green Dye, Weak Flux, Strong Flux, Copper Rod, Elemental Flux.
R.Vendor{ [2320] = 10, [2605] = 100, [2880] = 100, [3466] = 2000, [6217] = 124, [18567] = 150000 }
