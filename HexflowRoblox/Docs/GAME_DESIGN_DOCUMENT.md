# HEXFLOW — Game Design Document
### Roblox Studio | Witch Ocean World | Open-World Progression Game

---

## 1. GAME CONCEPT

**Hexflow** is a massive open-world Roblox game set in a magical ocean world populated by witch players, mystical islands, sea monsters, ancient spells, and rare legendary items. Players begin as novice witches with almost nothing and must explore, earn, upgrade, and master their craft across hundreds of hours of progression.

The game blends the cozy, expressive aesthetic of Heartopia with the deep ocean exploration and grinding mechanics of Blox Fruits, wrapped in a witch / dark fantasy visual style.

**Core Fantasy:** *"I am a witch discovering a magical world, growing my power, building my dream home, and becoming legendary."*

---

## 2. PROGRESSION SYSTEMS

### 2.1 Player Level (1 → 1,000+)

| Level Range | Name Tier | Access |
|---|---|---|
| 1–10 | Novice Witch | Starter Island, basic fishing, herb collecting |
| 11–25 | Apprentice | Coral Reef Island, basic spells, row boat unlock |
| 26–50 | Journeyman | Storm Reaches, thunder spells, enchanted broomstick |
| 51–80 | Adept Witch | Sunken Temple, rare fishing, potion mastery |
| 81–120 | Sorceress | Ember Peak, fire magic, phoenix mount |
| 121–200 | Arcane Mistress | Crystal Caverns, rare artifacts, legendary crafting |
| 201–350 | Grand Witch | Void Rift, shadow magic, mythical mounts |
| 351–500 | Elder Sorceress | Celestial Archive, ancient spells, mythical housing |
| 501–750 | Hex Empress | Astral Plane, god-tier gear, cosmic abilities |
| 751–1000 | Legendary Hexflow | World Boss access, endgame dominance |

**XP Sources:**
- Fishing: 5–150 XP per catch (rarity dependent)
- Herb collecting: 3–30 XP per herb
- Crafting: 10–200 XP per recipe
- Quest completion: 50–5,000 XP
- Ritual completion: 100–1,000 XP
- Tournament wins: 500–5,000 XP
- Island discovery: 500 XP (first time)
- Sea monster kills: 200–2,000 XP

---

### 2.2 Skill Levels (Each 1 → 100)

Every skill levels independently based on use:

| Skill | How to Level | Max Bonus at 100 |
|---|---|---|
| **Fishing** | Catch fish, catch rarer fish | +100% gold from fishing, unlock legendary rod slot |
| **Herbalism** | Collect herbs, rare plants | +100% herb yield, see hidden plants on minimap |
| **Crafting** | Craft items | -50% crafting time, unlock secret recipes |
| **Combat** | Fight sea monsters, tournaments | +50% damage, unlock combo spells |
| **Magic** | Cast spells, rituals | +100% spell power, unlock elder spells |
| **Exploration** | Discover islands, hidden spots | +25% move speed, see secret routes on map |
| **Trading** | Buy/sell at shops | -25% shop prices, unlock VIP vendor |

---

### 2.3 Level-Up Rewards Table

| Level | Reward |
|---|---|
| 5 | Unlock Fishing Rod Slot 2 |
| 10 | Unlock Coral Reef Island |
| 15 | Unlock Enchanted Broomstick shop |
| 20 | Unlock Potion Crafting |
| 25 | Unlock Row Boat |
| 30 | Unlock Combat Spells |
| 40 | Unlock House Expansion Slot 2 |
| 50 | Unlock Sunken Temple Island |
| 60 | Unlock Phoenix Mount |
| 75 | Unlock Legendary Fishing |
| 100 | Unlock Crystal Caverns, Title "Sorceress" |
| 150 | Unlock Shadow Magic Tree |
| 200 | Unlock Grand Witch housing tier |
| 300 | Unlock Void Rift |
| 500 | Unlock Astral Plane |
| 750 | Unlock World Boss Raids |

---

## 3. WORLD MAP — ISLANDS

### 3.1 Island Roster (12 islands + 5 hidden)

```
                    [Celestial Archive]   [Astral Plane]
                           |                    |
          [Void Rift] ─────┼────────────────────┘
               |           |
    [Crystal Caverns]  [Ember Peak]
               |           |
         [Sunken Temple]───┘
               |
      [Storm Reaches]──[Shipwreck Shoals]
               |
      [Coral Reef Island]──[Mushroom Atoll]
               |
        [STARTER ISLAND]──[Pebble Cove]
```

### 3.2 Island Details

---

#### 🏝️ Starter Island (Level 0+)
**Biome:** Lush green, warm ocean, gentle waves
**Vibe:** Safe, cozy, welcoming — tutorial zone
**Activities:**
- Basic fishing (common fish)
- Herb collecting (lavender, sage, mint)
- Starter quest line from Elder Witch NPC
- Broomstick vendor (starter broomsticks)
- Basic crafting table
**Resources:** Lavender, Sage, Common Fish, River Stones, Birch Wood
**Vendors:** Starter Shop, Herb Collector (NPC buyer), Potion Apprentice
**Drops:** Common → Uncommon items only

---

#### 🌊 Pebble Cove (Level 3+)
**Biome:** Rocky cove, shallow tide pools
**Vibe:** Peaceful, slightly mysterious
**Activities:**
- Tide pool creature collection
- Shell hunting (crafting materials)
- Minor fishing spots
**Resources:** Starfish, Coral Fragments, Sea Glass, Kelp, Tide Pool Crabs
**Secret:** Hidden chest spawns every 30 minutes in the sea cave

---

#### 🪸 Coral Reef Island (Level 10+)
**Biome:** Tropical, vibrant underwater-adjacent
**Vibe:** Colorful, alive, a step up from starter
**Activities:**
- Reef fishing (better fish variety)
- Coral harvesting (crafting material)
- First combat encounter: Reef Guardians
**Resources:** Coral, Tropical Fish, Sea Pearls, Anemone Extract
**Vendors:** Coral Witch Merchant, Combat Trainer NPC
**New Unlock:** Basic Combat Spells, Row Boat purchase

---

#### 🍄 Mushroom Atoll (Level 15+)
**Biome:** Bioluminescent island, giant glowing mushrooms
**Vibe:** Magical, slightly eerie, beautiful at night
**Activities:**
- Glowing mushroom harvesting
- Spore rituals (earn ritual XP)
- Rare creature: Spore Sprites (tameable pets)
**Resources:** Glowing Spores, Mycelium Web, Bioluminescent Dye, Spirit Caps
**Secret:** Night-only area unlocks between 8pm–4am server time

---

#### ⚡ Storm Reaches (Level 25+)
**Biome:** Permanent storm clouds, lightning-struck rocky island
**Vibe:** Dangerous, dramatic, high-risk/high-reward
**Activities:**
- Lightning herb collection (rare, only during storm events)
- Storm sea monster fights
- Thunder spell learning
**Resources:** Storm Crystal, Thunder Essence, Charged Stones, Stormfish
**Danger:** Sea monsters patrol the approach waters

---

#### 🚢 Shipwreck Shoals (Level 20+)
**Biome:** Graveyard of old ships, foggy
**Vibe:** Haunted, treasure-focused
**Activities:**
- Treasure diving (timed mini-game)
- Ghost ship exploration
- Rare salvage crafting
**Resources:** Salvaged Metal, Ghost Dust, Antique Maps, Haunted Gems
**Secret:** Ghost Captain boss spawns randomly — rare loot table

---

#### 🏛️ Sunken Temple (Level 50+)
**Biome:** Ancient ruins half-submerged in glowing water
**Vibe:** Archaeological, powerful, mysterious
**Activities:**
- Ancient artifact excavation
- Temple ritual chambers
- Rare Priestess mob fights
**Resources:** Ancient Stones, Priestess Robes, Ritual Candles, Sacred Fish
**Vendors:** Ancient Spell Merchant — sells spells unavailable elsewhere

---

#### 🔥 Ember Peak (Level 80+)
**Biome:** Volcanic island, rivers of lava, ash clouds
**Vibe:** Intense, dramatic, high-level
**Activities:**
- Lava fishing (fireproof rod required)
- Volcano herb collecting
- Fire elemental fights
**Resources:** Magma Ore, Fire Crystals, Ember Blossoms, Lava Eels
**New Unlock:** Phoenix Mount vendor, Fire Magic spells
**Danger:** Periodic volcano eruption event — stay or flee for bonus loot

---

#### 💎 Crystal Caverns (Level 100+)
**Biome:** Enormous cave system below the ocean
**Vibe:** Glittering, alien, otherworldly
**Activities:**
- Crystal mining
- Rare gem fishing in underground pools
- Cave creature hunts
**Resources:** Prismatic Crystal, Echo Shards, Rainbow Fish, Cavern Silk
**Crafting:** Legendary item components only available here

---

#### 🌑 Void Rift (Level 200+)
**Biome:** Torn reality zone — dark void with floating islands
**Vibe:** Endgame, intimidating, prestigious
**Activities:**
- Shadow herb harvesting
- Void creature combat
- Dark ritual circles
**Resources:** Void Essence, Shadow Scales, Rift Stone, Spectral Fish
**Drops:** Epic → Mythical items, legendary spell components

---

#### 📚 Celestial Archive (Level 350+)
**Biome:** Floating island library, golden clouds
**Vibe:** Prestigious, elite, beautiful
**Activities:**
- Ancient tome study (passive skill XP over time)
- Celestial creature taming
- Sky fishing (floating fish species)
**Resources:** Starlight Ink, Cloud Cotton, Astral Fish, Moon Dust

---

#### 🌌 Astral Plane (Level 500+)
**Biome:** Pure magical dimension
**Vibe:** Endgame prestige zone
**Activities:**
- World Boss raids (group content)
- Astral artifact hunting
- Cosmic ritual casting
**Special:** World Bosses — massive boss fights, server-wide events

---

#### 🔐 Hidden Islands (5 total)

| Island | How to Find | Level | Reward |
|---|---|---|---|
| Witch's Garden | Follow rare butterfly NPC | 30 | Exclusive garden seeds |
| Mermaid Grotto | Dive at a specific ocean location | 45 | Mermaid companion pet |
| Sky Whale Island | Ride sky whale creature | 100 | Legendary mount spawn |
| Time Rift Pocket | Random ocean anomaly | 150 | Time-locked rare items |
| The Void Core | Complete a 10-step quest chain | 300 | Mythical housing blueprint |

---

## 4. TRANSPORTATION SYSTEM

### 4.1 Broomsticks (Primary Vehicle)

| Name | Rarity | Speed | Price | Level Required | Special |
|---|---|---|---|---|---|
| Twig Broomstick | Common | 20 | Free / Starter | 1 | None |
| Pine Broomstick | Common | 28 | 500g | 3 | None |
| Enchanted Oak Broom | Uncommon | 38 | 2,000g | 8 | Slight height boost |
| Silver Witch Broom | Uncommon | 48 | 5,000g | 15 | Glow trail |
| Stormrider Broom | Rare | 62 | 15,000g | 25 | Lightning trail |
| Crimson Hex Broom | Rare | 72 | 30,000g | 35 | Fire trail |
| Crystal Broom | Epic | 85 | 80,000g | 60 | Crystal particle VFX |
| Shadow Broom | Epic | 95 | 150,000g | 80 | Shadow trail, stealth mode |
| Void Broom | Legendary | 115 | 500,000g | 200 | Void portal dash |
| Celestial Broom | Legendary | 135 | 1,500,000g | 350 | Fly above storm clouds |
| Phoenix Broom | Mythical | 160 | Crafted only | 500 | Phoenix burst speed |
| Astral Broom | Mythical | 200 | World Boss drop | 750 | Phase through obstacles |

### 4.2 Mounts (Rideable Creatures)

| Name | Rarity | Type | Unlock | Ability |
|---|---|---|---|---|
| Sparrow | Common | Air | Level 5 | Basic flight |
| Sea Turtle | Common | Water | Level 10 | Swim faster in water |
| Storm Hawk | Uncommon | Air | Level 20 | Fly through storms safely |
| Reef Manta | Uncommon | Water | Level 25 | Breathe underwater |
| Thunder Stallion | Rare | Ground/Air | Level 40 | Lightning speed burst |
| Ocean Dragon Cub | Rare | Water/Air | Level 50 | Breathe underwater + fly |
| Phoenix | Epic | Air | Level 80 | Fireblast, fast speed |
| Void Serpent | Epic | All | Level 150 | All terrain |
| Celestial Unicorn | Legendary | Air | Level 250 | Teleport short distances |
| Ancient Sea Dragon | Legendary | Water/Air | Level 400 | Summon sea waves |
| Cosmic Star Whale | Mythical | All | World Boss drop | Fly between islands instantly |

### 4.3 Boats

| Name | Rarity | Speed | Passengers | Price |
|---|---|---|---|---|
| Rowboat | Common | 15 | 1 | 800g |
| Fishing Skiff | Common | 20 | 2 | 3,000g |
| Merchant Sloop | Uncommon | 30 | 4 | 25,000g |
| Storm Galleon | Rare | 45 | 8 | 120,000g |
| Enchanted Frigate | Epic | 60 | 12 | 500,000g |
| Crystal Yacht | Legendary | 80 | 20 | 2,000,000g |

---

## 5. HOUSING SYSTEM

### 5.1 House Tiers

| Tier | Name | Cost | Rooms | Special |
|---|---|---|---|---|
| 1 | Witch's Hut | Free | 1 | Starter home |
| 2 | Forest Cottage | 5,000g | 3 | Garden plot unlocked |
| 3 | Stone Manor | 50,000g | 6 | Crafting room, storage room |
| 4 | Arcane Tower | 250,000g | 10 | Magic lab, portal room |
| 5 | Grand Witch Castle | 1,000,000g | 20 | Multiple towers, courtyard |
| 6 | Sky Fortress | 5,000,000g | 30 | Floating, view of all ocean |
| 7 | Void Palace | 15,000,000g | 50 | Phase-shift entrance, void aesthetic |
| 8 | Celestial Sanctum | Crafted (Mythical) | Unlimited | Auto-teleport, legendary aura |

### 5.2 House Features (Per Tier)

- **Crafting Room** (Tier 3+): -10% crafting time
- **Storage Room** (Tier 3+): +50 inventory slots
- **Garden** (Tier 2+): Grow magical plants passively
- **Ritual Chamber** (Tier 4+): Ritual XP +25%
- **Portal Room** (Tier 4+): Fast-travel to any owned portal location
- **Trophy Room** (Tier 3+): Display legendary catches, rare items
- **Guest Room** (Tier 5+): Friends can visit and tour

### 5.3 House Decorations (Buyable)

**Categories:** Furniture | Wallpaper | Floors | Lighting | Gardens | Trophies | Rugs | Artwork | Outdoor

Each category has 30–50 items ranging from Common (50g) to Mythical (500,000g).

---

## 6. RARE ITEM SYSTEM

### 6.1 Rarity Tiers

| Rarity | Colour | Drop Rate (base) | Glow |
|---|---|---|---|
| Common | Grey | 60% | None |
| Uncommon | Green | 25% | Subtle shimmer |
| Rare | Blue | 10% | Soft glow |
| Epic | Purple | 4% | Pulsing glow |
| Legendary | Orange/Gold | 0.9% | Radiant aura |
| Mythical | Rainbow | 0.1% | Full visual effect + sound |

### 6.2 Legendary Items (24 total)

| Item | Type | Source | Effect |
|---|---|---|---|
| Starweave Rod | Fishing Rod | Crafted (Lv75) | +100% rare fish chance |
| Moonshadow Rod | Fishing Rod | World Boss | +200% legendary fish chance |
| Void Cauldron | Crafting | Void Rift | Can craft Mythical items |
| Phoenix Feather Wand | Wand/Weapon | Phoenix drop | AOE fire spell |
| Celestial Tome | Spell Book | Celestial Archive | Unlocks 3 elder spells |
| Ancient Sea Crown | Hat | Sunken Temple | +50% XP in water |
| Stormwitch Cloak | Armour | Crafted (Storm materials) | Lightning immunity |
| Void Eye Amulet | Accessory | Void Rift boss | See hidden items on map |
| Mermaid's Tear | Accessory | Mermaid Grotto | Breathe underwater |
| Time Crystal Watch | Accessory | Time Rift Pocket | All skill XP +25% |
| Dragon Scale Robe | Armour | Ocean Dragon drop | +75% HP |
| Elder Witch Hat | Hat | World Boss | +100% magic power |

### 6.3 Mythical Items (10 total — rarest in the game)

| Item | Source | Effect |
|---|---|---|
| Astral Broom | World Boss | Max speed, phase dash |
| Cosmic Star Whale | World Boss | Instant island travel |
| Celestial Sanctum Blueprint | Void Core quest chain | Tier 8 house |
| Rainbow Cauldron | Craft (all 6 legendary cauldrons) | Auto-craft queue |
| God's Fishing Rod | Level 1000 reward | Catch Mythical fish |
| Chronos Hourglass | Time Rift (rare drop) | Freeze all timers for 1 hr |
| Shadow Weave Robe | 100 Void Rift kills | Invisibility spell |
| World Serpent Scale | Sea Serpent World Boss | +200% HP + damage |
| Primordial Spell Orb | Astral Plane (all 5 orbs combined) | Unlock Primordial Magic tree |
| Living Spellbook | Complete all 200 quests | All spells available |

---

## 7. SPELL SYSTEM

### 7.1 Spell Schools

1. **Nature Magic** — Herb-themed, healing, plant summoning
2. **Storm Magic** — Lightning, wind, area damage
3. **Fire Magic** — Burning, AOE, speed burst
4. **Shadow Magic** — Stealth, drain, fear
5. **Void Magic** — Teleport, reality tears, heavy damage
6. **Celestial Magic** — Divine healing, time manipulation, flight

### 7.2 Spell Progression Per School (6 tiers each)

**Example — Storm Magic:**

| Tier | Spell | Level Required | Effect |
|---|---|---|---|
| 1 | Spark | 15 | Single target lightning |
| 2 | Chain Lightning | 30 | Hits 3 targets |
| 3 | Storm Call | 50 | AOE lightning rain |
| 4 | Thunder Clap | 80 | Stuns + damages |
| 5 | Sky Wrath | 130 | Summons full lightning storm |
| 6 | Divine Thunder | 250 | Destroys obstacles, massive AOE |

---

## 8. MONETIZATION SYSTEM

### 8.1 Currency System

| Currency | Name | How Earned | Used For |
|---|---|---|---|
| Primary | **Gold** | All gameplay activities | Most purchases |
| Premium | **Moon Crystals** | Robux purchase, rare drops, ad watching | Premium items, speed-ups |
| Seasonal | **Festival Tokens** | Seasonal events | Exclusive seasonal cosmetics |

**Moon Crystals Exchange Rate:**
- 100 Robux = 500 Moon Crystals
- 500 Robux = 3,000 Moon Crystals (+20% bonus)
- 1,000 Robux = 7,500 Moon Crystals (+50% bonus)
- 2,000 Robux = 20,000 Moon Crystals (+100% bonus)

### 8.2 Ad Reward System (Core to Design)

Players voluntarily watch ads (Roblox integrated) to earn:

| Ad Type | Reward | Cooldown |
|---|---|---|
| Standard Ad (30s) | +100 Gold + 10 Moon Crystals | 10 minutes |
| Bonus Ad (unskippable 30s) | +50% gold for 15 minutes | 30 minutes |
| Double XP Ad | +100% XP for 20 minutes | 1 hour |
| Crafting Speed Ad | Skip 1 crafting wait timer | Per craft |
| Fishing Luck Ad | +50% rare fish chance for 10 minutes | 30 minutes |

**Daily Ad Cap:** 20 standard ads per day (200 Moon Crystals + 2,000 Gold max daily from ads)

**Anti-Abuse:** Ad rewards tied to server-side validation via Roblox AdService.

### 8.3 Game Passes (One-Time Purchase)

| Game Pass | Price (Robux) | Benefit |
|---|---|---|
| Witch's Favour | 149 R$ | +25% gold from all activities, permanently |
| Storage Expansion | 99 R$ | +100 inventory slots |
| Double XP Aura | 199 R$ | Permanent +50% XP (all sources) |
| Crafting Mastery | 149 R$ | -25% crafting time, permanent |
| Premium Broomstick | 299 R$ | Exclusive Moonlight Broom (Rare tier, cosmetic) |
| VIP House Plot | 399 R$ | Expanded home plot, VIP build tools |
| Sea Witch Bundle | 799 R$ | All above at 30% discount |

### 8.4 Developer Products (Repeatable Purchases)

| Product | Price | Effect |
|---|---|---|
| Gold Pouch (S) | 49 R$ | +10,000 Gold |
| Gold Pouch (M) | 149 R$ | +40,000 Gold |
| Gold Pouch (L) | 299 R$ | +100,000 Gold |
| Gold Pouch (XL) | 799 R$ | +350,000 Gold |
| Moon Crystal Pack | 99 R$ | +2,500 Moon Crystals |
| XP Boost (1hr) | 49 R$ | +100% XP for 1 hour |
| Skill Reset Token | 99 R$ | Reset any 1 skill tree |

### 8.5 Monetization Philosophy

- **Free players** can reach all content — it just takes longer
- **Paying players** get cosmetics + time savings, not exclusive power
- **Ad watchers** are rewarded meaningfully and frequently
- **No pay-to-win** — strongest items are only craftable or boss drops
- **Economy balance:** Inflation-controlled by gold sinks (house upgrades, crafting costs)

---

## 9. PLAYER RETENTION MECHANICS

### 9.1 Daily Systems

| System | What Happens | Why It Retains |
|---|---|---|
| Daily Login Streak | Day 1: 100g, Day 7: Rare item, Day 30: Legendary loot box | Builds habit |
| Daily Quests (5) | Rotate every 24 hours | Fresh goals every day |
| Daily Fish of the Day | Bonus gold for catching specific fish | Encourages daily fishing |
| Daily Ritual | 1 ritual available, big XP reward | Quick meaningful session |
| Server Event | Random world event (storm, monster surge, treasure flood) | FOMO |

### 9.2 Weekly Systems

| System | Description |
|---|---|
| Weekly Tournament | PvP spell combat, top 10 win exclusive titles |
| Weekly Fishing Contest | Most fish caught, rarest catch — prizes for top 3 |
| Weekly Crafting Challenge | Specific recipe, first 5 to complete win bonus |
| Guild Quests | Group quests for shared rewards |

### 9.3 Seasonal Events (4 per year)

| Season | Theme | Exclusive Content |
|---|---|---|
| Spring (March) | Bloom Festival | Cherry blossom decorations, spring creatures, sakura broom |
| Summer (June) | Ocean Solstice | Mermaid event, beach gear, coral house set |
| Autumn (September) | Hex Harvest | Halloween-lite, pumpkin house set, ghost mount |
| Winter (December) | Crystal Eve | Snow island, snowstorm event, ice witch gear |

### 9.4 Social Retention

- **Guild system** — up to 20 players, shared guild house, shared goals
- **Visiting** — visit friends' homes, leave reactions
- **Trading** — player-to-player item trading (gold economy)
- **Leaderboards** — richest player, highest level, most fish caught
- **Titles / Badges** — show off achievements
- **Mentor system** — high level players can mentor beginners for bonus XP

### 9.5 The Grind Loop (Why Players Keep Playing)

```
Goal → Grind → Reward → New Goal

Example progression path:
Level 1 → Want better broom → Fish until you can afford it →
Buy Silver Broom → Want Storm Broom → Need Level 25 →
Grind quests → Level 25 → Need 30,000g → Fish + quests →
Buy Storm Broom → Want better broom → Need Level 35 → ...
(This loop continues for 1,000+ levels)
```

**The key:** There must ALWAYS be something 2–3 steps ahead that is desirable but achievable.

---

## 10. WORLD EVENTS

| Event | Trigger | Duration | Reward |
|---|---|---|---|
| Sea Serpent Surge | Random (daily) | 20 min | Double gold from sea kills |
| Magical Storm | Weather system | 30–60 min | Storm herbs only appear now |
| Treasure Flood | Hourly | 10 min | Extra chests on all islands |
| World Boss (Leviathan) | Weekly server event | 1 hour | Legendary/Mythical loot pool |
| Blood Moon Ritual | Monthly | 2 hours | Double ritual XP, rare drops |
| Ancient Shipwreck | Random | 15 min | Mass treasure on ocean surface |

---

## 11. ECONOMY DESIGN

### 11.1 Gold Sources (Inflation-controlled)
- Fishing: 10–50,000g per catch (rarity scaled)
- Herb selling: 5–2,000g per herb
- Crafting & selling: 2–10x material value
- Quest rewards: 100–100,000g
- Tournament winnings: 500–50,000g
- Daily ad watching: up to 2,000g/day
- Leaderboard placement: 10,000–500,000g (weekly)

### 11.2 Gold Sinks (Anti-Inflation)
- House upgrades (up to 15,000,000g)
- Broomstick purchases (up to 1,500,000g)
- Furniture (endless cosmetic spending)
- Tournament entry fees (100–10,000g per entry)
- Crafting material costs
- Mount purchases

---

## 12. TECHNICAL ARCHITECTURE (Roblox)

### 12.1 Service Architecture
```
Server:
  DataService     → DataStore, player data save/load
  CurrencyService → Gold + Moon Crystal management
  ProgressionService → XP, levels, skill levels
  IslandService   → Zone access, island data
  FishingService  → Mini-game server logic, loot tables
  CraftingService → Recipe validation, timer management
  ShopService     → Purchase validation, item delivery
  QuestService    → Quest state, progress tracking
  TournamentService → PvP matchmaking, bracket system
  AdService       → Ad reward validation
  HousingService  → Furniture placement, house upgrades
  SpawnService    → NPC/creature/event spawning

Client:
  UIController    → HUD, menus, popups
  FishingController → Timing bar mini-game input
  MountController → Mount/dismount, flight input
  ChatController  → Custom chat commands
  AudioController → Dynamic music + SFX
```

### 12.2 Data Structure (Per Player)
```lua
{
  level = 1,
  xp = 0,
  gold = 100,
  moonCrystals = 0,
  skills = { fishing=1, herbalism=1, crafting=1, combat=1, magic=1, exploration=1, trading=1 },
  skillXP = { ... },
  inventory = {},
  equippedBroom = "broom_twig",
  equippedMount = "",
  equippedOutfit = "",
  houseTier = 1,
  homeFurniture = {},
  unlockedIslands = { "starter_island" },
  unlockedSpells = {},
  completedQuests = {},
  activeQuests = {},
  loginStreak = 0,
  lastLogin = "",
  dailyAdCount = 0,
  lastAdDate = "",
  totalGoldEarned = 0,
  totalFishCaught = 0,
  guildId = "",
  titles = {},
  gamePasses = {},
}
```

---

*Document Version 1.0 — Hexflow Game Design*
