--[[
    SpellData.lua — Hexflow
    All 6 magic schools × 6 spells each = 36 spells total.
    Schools: Nature, Storm, Fire, Shadow, Void, Celestial
    Spells are unlocked via Spell Books and the Magic skill.
    Damage/effect numbers are base values; scaled by Magic skill in combat.
]]

local SpellData = {}

--[[
    Each spell:
        id          string
        name        string
        school      string  (Nature | Storm | Fire | Shadow | Void | Celestial)
        tier        number  (1=Basic, 2=Intermediate, 3=Advanced, 4=Master, 5=Legendary, 6=Mythical)
        magicSkillReq number (Magic skill level required)
        levelReq    number
        manaCost    number
        cooldown    number  (seconds)
        damage      number  (0 for utility spells)
        effect      string  (brief description of effect)
        combatUse   bool    (usable in tournaments/combat)
        utilityUse  bool    (usable in exploration/world)
]]

SpellData.SPELLS = {

    -- ══ NATURE SCHOOL ══════════════════════════════════════════════════════════
    {
        id="nature_heal",       name="Herbal Mend",         school="Nature", tier=1,
        magicSkillReq=1,  levelReq=10,  manaCost=20, cooldown=8,  damage=0,
        effect="Heals 30 HP. In combat: restores health. Out of combat: also speeds up herb grow timers by 10%.",
        combatUse=true, utilityUse=true,
    },
    {
        id="nature_vine_snare", name="Vine Snare",          school="Nature", tier=2,
        magicSkillReq=10, levelReq=15,  manaCost=30, cooldown=12, damage=15,
        effect="Roots enemy for 3 seconds. Deals 15 damage over 3 seconds.",
        combatUse=true, utilityUse=false,
    },
    {
        id="nature_spore_cloud",name="Spore Cloud",         school="Nature", tier=3,
        magicSkillReq=25, levelReq=25,  manaCost=45, cooldown=20, damage=25,
        effect="AOE cloud. 25 damage + 20% speed reduction for 4 seconds to nearby enemies.",
        combatUse=true, utilityUse=false,
    },
    {
        id="nature_overgrowth", name="Overgrowth",          school="Nature", tier=4,
        magicSkillReq=45, levelReq=40,  manaCost=60, cooldown=30, damage=40,
        effect="Massive vines explode outward. 40 AOE damage + healing barrier for caster (25 HP shield).",
        combatUse=true, utilityUse=false,
    },
    {
        id="nature_lifebloom",  name="Lifebloom",           school="Nature", tier=5,
        magicSkillReq=70, levelReq=80,  manaCost=80, cooldown=45, damage=0,
        effect="Legendary heal. Restores 120 HP over 6 seconds. Also grants +15% all bonuses for 10 min out of combat.",
        combatUse=true, utilityUse=true,
    },
    {
        id="nature_tidal_wave", name="Nature's Tidal Wave",  school="Nature", tier=6,
        magicSkillReq=90, levelReq=150, manaCost=120,cooldown=90, damage=100,
        effect="Mythical. A wave of nature energy. 100 damage to all enemies nearby. Stuns for 5s. Out of combat: doubles herb yield on current island for 2 min.",
        combatUse=true, utilityUse=true,
    },

    -- ══ STORM SCHOOL ════════════════════════════════════════════════════════════
    {
        id="storm_lightning_bolt",name="Lightning Bolt",   school="Storm", tier=1,
        magicSkillReq=1,  levelReq=26,  manaCost=25, cooldown=6,  damage=35,
        effect="Fast single-target lightning. 35 damage.",
        combatUse=true, utilityUse=false,
    },
    {
        id="storm_thunder_step", name="Thunder Step",       school="Storm", tier=2,
        magicSkillReq=15, levelReq=32,  manaCost=35, cooldown=15, damage=20,
        effect="Dash in a direction with lightning speed. 20 damage to anything in path.",
        combatUse=true, utilityUse=true,
    },
    {
        id="storm_cyclone",      name="Cyclone",            school="Storm", tier=3,
        magicSkillReq=30, levelReq=45,  manaCost=50, cooldown=25, damage=55,
        effect="Wind vortex. 55 damage and pulls nearby enemies inward.",
        combatUse=true, utilityUse=false,
    },
    {
        id="storm_arc_burst",    name="Arc Burst",          school="Storm", tier=4,
        magicSkillReq=50, levelReq=70,  manaCost=65, cooldown=35, damage=70,
        effect="Lightning arcs between all nearby enemies. 70 damage each. Chains up to 5 targets.",
        combatUse=true, utilityUse=false,
    },
    {
        id="storm_deep_current", name="Deep Current",       school="Storm", tier=5,
        magicSkillReq=75, levelReq=120, manaCost=90, cooldown=50, damage=0,
        effect="Legendary utility. Creates a magical current under your boat — +100% boat speed for 5 min. In combat: massive knockback wave.",
        combatUse=true, utilityUse=true,
    },
    {
        id="storm_tempest_surge",name="Tempest Surge",      school="Storm", tier=6,
        magicSkillReq=95, levelReq=200, manaCost=130,cooldown=120,damage=150,
        effect="Mythical. Summons a full tempest. 150 AOE damage, stuns enemies for 8s, grants caster storm immunity for 30s.",
        combatUse=true, utilityUse=false,
    },

    -- ══ FIRE SCHOOL ══════════════════════════════════════════════════════════════
    {
        id="fire_fireball",      name="Fireball",           school="Fire", tier=1,
        magicSkillReq=1,  levelReq=60,  manaCost=30, cooldown=7,  damage=45,
        effect="Classic fireball. 45 damage on impact, 10 fire damage per second for 3s.",
        combatUse=true, utilityUse=false,
    },
    {
        id="fire_ember_burst",   name="Ember Burst",        school="Fire", tier=2,
        magicSkillReq=15, levelReq=68,  manaCost=40, cooldown=14, damage=35,
        effect="Explodes in a cone. 35 damage to up to 3 enemies.",
        combatUse=true, utilityUse=false,
    },
    {
        id="fire_inferno",       name="Inferno",            school="Fire", tier=3,
        magicSkillReq=30, levelReq=80,  manaCost=55, cooldown=28, damage=80,
        effect="Sustained fire AOE. 80 damage over 4 seconds. Lights ground on fire (denies area).",
        combatUse=true, utilityUse=false,
    },
    {
        id="fire_phoenix_shroud",name="Phoenix Shroud",     school="Fire", tier=4,
        magicSkillReq=50, levelReq=100, manaCost=70, cooldown=40, damage=0,
        effect="Wraps caster in phoenix fire. 15 damage per second aura to nearby enemies. Heals 5 HP/s.",
        combatUse=true, utilityUse=false,
    },
    {
        id="fire_crystal_lance", name="Crystal Fire Lance", school="Fire", tier=5,
        magicSkillReq=75, levelReq=150, manaCost=95, cooldown=55, damage=120,
        effect="Legendary. A piercing lance of crystalized fire. 120 damage, penetrates all targets in line.",
        combatUse=true, utilityUse=false,
    },
    {
        id="fire_solar_eruption",name="Solar Eruption",     school="Fire", tier=6,
        magicSkillReq=95, levelReq=250, manaCost=140,cooldown=120,damage=200,
        effect="Mythical. Calls down a solar eruption. 200 damage in a massive radius. 3×3 island area on fire for 10s.",
        combatUse=true, utilityUse=false,
    },

    -- ══ SHADOW SCHOOL ════════════════════════════════════════════════════════════
    {
        id="shadow_blink",       name="Shadow Blink",       school="Shadow", tier=1,
        magicSkillReq=1,  levelReq=110, manaCost=25, cooldown=10, damage=20,
        effect="Short-range teleport with 20 damage on arrival.",
        combatUse=true, utilityUse=true,
    },
    {
        id="shadow_void_bolt",   name="Void Bolt",          school="Shadow", tier=2,
        magicSkillReq=15, levelReq=120, manaCost=35, cooldown=8,  damage=50,
        effect="Fast void projectile. 50 damage. Reduces target speed by 15% for 3s.",
        combatUse=true, utilityUse=false,
    },
    {
        id="shadow_dark_shroud", name="Dark Shroud",        school="Shadow", tier=3,
        magicSkillReq=30, levelReq=140, manaCost=50, cooldown=30, damage=0,
        effect="Makes caster nearly invisible for 6 seconds. Can still attack. Breaks on taking damage.",
        combatUse=true, utilityUse=true,
    },
    {
        id="shadow_hex_curse",   name="Hex Curse",          school="Shadow", tier=4,
        magicSkillReq=50, levelReq=170, manaCost=65, cooldown=40, damage=30,
        effect="Curses target. 30 damage now, plus 20 damage per 2s for 10s. Cannot be healed while cursed.",
        combatUse=true, utilityUse=false,
    },
    {
        id="shadow_phantom_dash",name="Phantom Dash",       school="Shadow", tier=5,
        magicSkillReq=75, levelReq=220, manaCost=85, cooldown=20, damage=60,
        effect="Legendary. Phase through obstacles. 60 damage to anything passed through. Ignores terrain for 3s.",
        combatUse=true, utilityUse=true,
    },
    {
        id="shadow_illusion_clone",name="Illusion Clone",   school="Shadow", tier=6,
        magicSkillReq=95, levelReq=350, manaCost=130,cooldown=90, damage=0,
        effect="Mythical. Creates 3 clones of the caster. Clones deal 30% of caster's damage. Lasts 15s.",
        combatUse=true, utilityUse=false,
    },

    -- ══ VOID SCHOOL ══════════════════════════════════════════════════════════════
    {
        id="void_rift_bolt",     name="Rift Bolt",          school="Void", tier=1,
        magicSkillReq=1,  levelReq=150, manaCost=35, cooldown=9,  damage=65,
        effect="A bolt of rift energy. 65 damage. Brief 1s stun.",
        combatUse=true, utilityUse=false,
    },
    {
        id="void_dimension_slash",name="Dimension Slash",   school="Void", tier=2,
        magicSkillReq=20, levelReq=160, manaCost=50, cooldown=16, damage=80,
        effect="Slashes through dimensional space. 80 damage. Cannot be blocked or dodged.",
        combatUse=true, utilityUse=false,
    },
    {
        id="void_collapse",      name="Void Collapse",      school="Void", tier=3,
        magicSkillReq=40, levelReq=180, manaCost=70, cooldown=35, damage=100,
        effect="Implodes a void point. 100 damage in large radius. Destroys terrain temporarily.",
        combatUse=true, utilityUse=false,
    },
    {
        id="void_null_zone",     name="Null Zone",          school="Void", tier=4,
        magicSkillReq=60, levelReq=220, manaCost=90, cooldown=50, damage=60,
        effect="Creates a null field. 60 damage per second inside the zone. Disables enemy spells. Lasts 6s.",
        combatUse=true, utilityUse=false,
    },
    {
        id="void_abyss_pull",    name="Abyss Pull",         school="Void", tier=5,
        magicSkillReq=80, levelReq=300, manaCost=110,cooldown=60, damage=90,
        effect="Legendary. Creates a gravitational void. 90 damage, pulls all nearby enemies inward. Out of combat: reveals hidden herb/fish nodes nearby.",
        combatUse=true, utilityUse=true,
    },
    {
        id="void_annihilation",  name="Void Annihilation",  school="Void", tier=6,
        magicSkillReq=98, levelReq=500, manaCost=180,cooldown=180,damage=350,
        effect="Mythical. The most destructive spell in Hexflow. 350 massive AOE damage. Brief server announcement for the caster.",
        combatUse=true, utilityUse=false,
    },

    -- ══ CELESTIAL SCHOOL ══════════════════════════════════════════════════════════
    {
        id="celestial_starfall", name="Starfall",           school="Celestial", tier=1,
        magicSkillReq=1,  levelReq=250, manaCost=40, cooldown=10, damage=70,
        effect="Stars rain down. 70 damage to target area.",
        combatUse=true, utilityUse=false,
    },
    {
        id="celestial_nova",     name="Celestial Nova",     school="Celestial", tier=2,
        magicSkillReq=20, levelReq=270, manaCost=55, cooldown=20, damage=100,
        effect="Nova explosion of celestial energy. 100 AOE damage. Briefly blinds nearby enemies.",
        combatUse=true, utilityUse=false,
    },
    {
        id="celestial_blessing", name="Celestial Blessing", school="Celestial", tier=3,
        magicSkillReq=40, levelReq=300, manaCost=75, cooldown=60, damage=0,
        effect="Legendary utility. Blesses the caster. +30% XP and gold for 15 min. Full HP and mana restore.",
        combatUse=false, utilityUse=true,
    },
    {
        id="celestial_wind_dash",name="Wind Dash",          school="Celestial", tier=4,
        magicSkillReq=60, levelReq=350, manaCost=60, cooldown=12, damage=50,
        effect="Fly in a straight line at incredible speed. 50 damage on collision. Travel utility out of combat.",
        combatUse=true, utilityUse=true,
    },
    {
        id="celestial_time_warp",name="Time Warp",          school="Celestial", tier=5,
        magicSkillReq=80, levelReq=450, manaCost=120,cooldown=90, damage=0,
        effect="Legendary. Briefly bends time. In combat: slows all enemies by 80% for 5s. Out of combat: reduces ALL cooldowns/timers by 50% for 3 min.",
        combatUse=true, utilityUse=true,
    },
    {
        id="celestial_cosmic_storm",name="Cosmic Storm",    school="Celestial", tier=6,
        magicSkillReq=99, levelReq=600, manaCost=200,cooldown=240,damage=500,
        effect="Mythical. The most powerful spell. 500 damage in a vast cosmic storm. Grants the caster Celestial Ascendant title for 1 hour. Server-wide announcement.",
        combatUse=true, utilityUse=false,
    },
}

-- ─── HELPERS ─────────────────────────────────────────────────────────────────
function SpellData.FindById(spellId)
    for _, spell in ipairs(SpellData.SPELLS) do
        if spell.id == spellId then return spell end
    end
    return nil
end

function SpellData.GetBySchool(school)
    local result = {}
    for _, spell in ipairs(SpellData.SPELLS) do
        if spell.school == school then
            table.insert(result, spell)
        end
    end
    return result
end

return SpellData
