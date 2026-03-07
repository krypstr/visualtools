using System.Collections.Generic;
using System.Linq;
using UnityEngine;
using Veloria.Player;

namespace Veloria.Catalog
{
    /// <summary>
    /// Master static catalog of every purchasable item in Veloria.
    /// Meshes/Materials/Prefabs are assigned via the companion CatalogLoader MonoBehaviour.
    /// This file defines IDs, prices, descriptions and progression data.
    /// </summary>
    public static class ItemCatalog
    {
        private static Dictionary<string, ItemData> _db;

        public static void Initialize(List<ItemData> runtimeItems)
        {
            _db = new Dictionary<string, ItemData>();
            foreach (var item in runtimeItems)
                _db[item.itemId] = item;

            // Merge hard-coded definitions (IDs and metadata only)
            foreach (var def in GetAllDefinitions())
                if (!_db.ContainsKey(def.itemId))
                    _db[def.itemId] = def;

            Debug.Log($"[ItemCatalog] Loaded {_db.Count} items.");
        }

        public static ItemData Get(string id)
        {
            if (_db == null) { Debug.LogWarning("[ItemCatalog] Not initialised."); return null; }
            _db.TryGetValue(id, out var data);
            return data;
        }

        public static ItemData GetOutfit(string id) => Get(id);

        public static List<ItemData> GetByCategory(ItemCategory cat)
            => _db?.Values.Where(i => i.category == cat).ToList() ?? new List<ItemData>();

        public static List<ItemData> GetVehicles()
            => GetByCategory(ItemCategory.Vehicle);

        public static List<ItemData> GetOutfitSets(GenderTarget gender)
            => _db?.Values
                   .Where(i => i.category == ItemCategory.OutfitSet
                            && (i.genderTarget == GenderTarget.All || i.genderTarget == gender))
                   .ToList() ?? new List<ItemData>();

        public static List<ItemData> GetFurniture()
            => _db?.Values
                   .Where(i => i.category == ItemCategory.FurnitureCozy
                             || i.category == ItemCategory.FurnitureModern
                             || i.category == ItemCategory.FurnitureRustic
                             || i.category == ItemCategory.FurnitureRoyal
                             || i.category == ItemCategory.FurnitureFuturistic)
                   .ToList() ?? new List<ItemData>();

        // ══════════════════════════════════════════════════════════════════════
        //  ALL ITEM DEFINITIONS
        // ══════════════════════════════════════════════════════════════════════
        static List<ItemData> GetAllDefinitions()
        {
            var items = new List<ItemData>();

            // ─── VEHICLES ──────────────────────────────────────────────────────
            // Ground — cheap to expensive, looks & speed improve significantly

            items.Add(new ItemData {
                itemId = "vehicle_bicycle", displayName = "Classic Bicycle",
                description = "A trusty starter bike. Simple, reliable, free.",
                category = ItemCategory.Vehicle, velPrice = 0, isStarterItem = true,
                vehicleType = VehicleType.Bicycle, vehicleSpeed = 12f,
                vehicleBoostDesc = "Pedal sprint gives +30% speed burst." });

            items.Add(new ItemData {
                itemId = "vehicle_skateboard", displayName = "Street Skateboard",
                description = "Cruise the village paths with style. Trick animations included.",
                category = ItemCategory.Vehicle, velPrice = 30, levelRequired = 2,
                vehicleType = VehicleType.Skateboard, vehicleSpeed = 10f,
                vehicleBoostDesc = "Ollie boost for short jumps." });

            items.Add(new ItemData {
                itemId = "vehicle_scooter", displayName = "Electric Scooter",
                description = "Zippy urban scooter with glowing wheels and electric hum.",
                category = ItemCategory.Vehicle, velPrice = 60, levelRequired = 3,
                vehicleType = VehicleType.Scooter, vehicleSpeed = 16f,
                vehicleBoostDesc = "Turbo mode for 3 seconds on cooldown." });

            items.Add(new ItemData {
                itemId = "vehicle_bmx", displayName = "BMX Stunt Bike",
                description = "Chromatic steel BMX. Perform front flips off ramps.",
                category = ItemCategory.Vehicle, velPrice = 100, levelRequired = 5,
                vehicleType = VehicleType.BMX, vehicleSpeed = 14f,
                vehicleBoostDesc = "Ramp trick — earn +1 Vel per trick landed." });

            items.Add(new ItemData {
                itemId = "vehicle_quad", displayName = "Off-Road Quad Bike",
                description = "Rugged quad with mud-splatter VFX. Climbs rough terrain in Ember Highlands.",
                category = ItemCategory.Vehicle, velPrice = 150, levelRequired = 10,
                vehicleType = VehicleType.QuadBike, vehicleSpeed = 22f,
                vehicleBoostDesc = "Terrain grip — never slows on dirt or gravel." });

            items.Add(new ItemData {
                itemId = "vehicle_sportscar", displayName = "Aurora Sports Car",
                description = "Sleek two-seater with neon underbody lights. Heads will turn.",
                category = ItemCategory.Vehicle, velPrice = 250, levelRequired = 15,
                vehicleType = VehicleType.SportsCar, vehicleSpeed = 35f,
                vehicleBoostDesc = "Nitrous boost: 2× speed for 4 seconds." });

            items.Add(new ItemData {
                itemId = "vehicle_musclecar", displayName = "Ironclad Muscle Car",
                description = "V8 roar, chrome hood, aggressive body kit. Dominates the highway.",
                category = ItemCategory.Vehicle, velPrice = 350, levelRequired = 20,
                vehicleType = VehicleType.MuscleCar, vehicleSpeed = 42f,
                vehicleBoostDesc = "Burnout launch: instant acceleration from 0." });

            items.Add(new ItemData {
                itemId = "vehicle_supercar", displayName = "Veloria Hypercar",
                description = "Ultra-rare supercar with aerodynamic wings. The pinnacle of road luxury.",
                category = ItemCategory.Vehicle, velPrice = 700, levelRequired = 30,
                vehicleType = VehicleType.SuperCar, vehicleSpeed = 65f,
                vehicleBoostDesc = "Aero mode: wings deploy for max cornering grip." });

            items.Add(new ItemData {
                itemId = "vehicle_truck", displayName = "Expedition Off-Road Truck",
                description = "Monster-sized truck with raised suspension. Rolls over any obstacle.",
                category = ItemCategory.Vehicle, velPrice = 500, levelRequired = 25,
                vehicleType = VehicleType.OffRoadTruck, vehicleSpeed = 28f,
                vehicleBoostDesc = "Cargo bay — carry 10 extra inventory items." });

            // Water vehicles
            items.Add(new ItemData {
                itemId = "vehicle_rowboat", displayName = "Wooden Rowboat",
                description = "Simple fishing rowboat. Essential for Meadow Coast fishing spots.",
                category = ItemCategory.Vehicle, velPrice = 80, levelRequired = 5,
                vehicleType = VehicleType.Rowboat, vehicleSpeed = 6f,
                vehicleBoostDesc = "Fishing from boat unlocks rare deep-water species." });

            items.Add(new ItemData {
                itemId = "vehicle_jetski", displayName = "Neon Jet Ski",
                description = "High-speed personal watercraft. Leaves a rainbow wake.",
                category = ItemCategory.Vehicle, velPrice = 200, levelRequired = 12,
                vehicleType = VehicleType.JetSki, vehicleSpeed = 30f,
                vehicleBoostDesc = "Wave jump: catch air off large waves." });

            items.Add(new ItemData {
                itemId = "vehicle_sailboat", displayName = "Sunfall Sailboat",
                description = "Elegant sailing vessel for long ocean voyages. Carry 3 friends.",
                category = ItemCategory.Vehicle, velPrice = 300, levelRequired = 18,
                vehicleType = VehicleType.Sailboat, vehicleSpeed = 14f,
                vehicleBoostDesc = "Wind sail: free speed boost when sailing with the wind." });

            items.Add(new ItemData {
                itemId = "vehicle_speedboat", displayName = "Tempest Speedboat",
                description = "Aggressive racing speedboat. Fastest water vehicle available.",
                category = ItemCategory.Vehicle, velPrice = 450, levelRequired = 25,
                vehicleType = VehicleType.Speedboat, vehicleSpeed = 50f,
                vehicleBoostDesc = "Torpedo mode: brief straight-line dash." });

            items.Add(new ItemData {
                itemId = "vehicle_yacht", displayName = "Crystal Yacht",
                description = "Luxury mega-yacht with a sun deck, DJ booth, and mini-pool.",
                category = ItemCategory.Vehicle, velPrice = 900, levelRequired = 40,
                vehicleType = VehicleType.Yacht, vehicleSpeed = 20f,
                vehicleBoostDesc = "Party deck: host 6 friends, earns bonus social XP." });

            // Air vehicles
            items.Add(new ItemData {
                itemId = "vehicle_hangglider", displayName = "Hang Glider",
                description = "Basic aluminium hang glider. First taste of sky exploration.",
                category = ItemCategory.Vehicle, velPrice = 180, levelRequired = 15,
                vehicleType = VehicleType.HangGlider, vehicleSpeed = 18f,
                vehicleBoostDesc = "Thermal lift: auto-rises near mountains." });

            items.Add(new ItemData {
                itemId = "vehicle_paraglider", displayName = "Paraglider Pro",
                description = "Vivid canopy paraglider. Better steering, longer flight time.",
                category = ItemCategory.Vehicle, velPrice = 280, levelRequired = 20,
                vehicleType = VehicleType.Paraglider, vehicleSpeed = 22f,
                vehicleBoostDesc = "Speed run: dive tucks boost speed by 40%." });

            items.Add(new ItemData {
                itemId = "vehicle_balloon", displayName = "Hot Air Balloon",
                description = "Majestic wicker balloon with a flame-lit sky basket. Slow but scenic.",
                category = ItemCategory.Vehicle, velPrice = 400, levelRequired = 28,
                vehicleType = VehicleType.HotAirBalloon, vehicleSpeed = 10f,
                vehicleBoostDesc = "Altitude unlock: reach Sky Archipelago pre-requisite." });

            items.Add(new ItemData {
                itemId = "vehicle_gyroplane", displayName = "Thunderwing Gyroplane",
                description = "Sleek gyroplane with twin rotors. Fast and precise aerial control.",
                category = ItemCategory.Vehicle, velPrice = 600, levelRequired = 35,
                vehicleType = VehicleType.Gyroplane, vehicleSpeed = 45f,
                vehicleBoostDesc = "Rotor boost: vertical climb for 5 seconds." });

            items.Add(new ItemData {
                itemId = "vehicle_privatejet", displayName = "Veloria Private Jet",
                description = "Gold-trimmed private jet. The ultimate status symbol in Veloria.",
                category = ItemCategory.Vehicle, velPrice = 1200, levelRequired = 50,
                vehicleType = VehicleType.PrivateJet, vehicleSpeed = 100f,
                vehicleBoostDesc = "Instant fast-travel to any unlocked zone." });

            // ─── OUTFIT SETS — FEMALE ─────────────────────────────────────────

            items.Add(new ItemData {
                itemId = "outfit_f_spring_breeze", displayName = "Spring Breeze Set",
                description = "Floral sundress, strappy sandals, and a wide-brim sun hat. Light and breezy.",
                category = ItemCategory.OutfitSet, genderTarget = GenderTarget.FemaleOnly,
                velPrice = 45, levelRequired = 1 });

            items.Add(new ItemData {
                itemId = "outfit_f_active_life", displayName = "Active Life Set",
                description = "Colour-blocked sports bra, leggings, and chunky sneakers. Made to move.",
                category = ItemCategory.OutfitSet, genderTarget = GenderTarget.FemaleOnly,
                velPrice = 50, levelRequired = 2 });

            items.Add(new ItemData {
                itemId = "outfit_f_power_suit", displayName = "Power Suit",
                description = "Tailored blazer, high-waist trousers, and pointed heels. Boardroom ready.",
                category = ItemCategory.OutfitSet, genderTarget = GenderTarget.FemaleOnly,
                velPrice = 75, levelRequired = 5 });

            items.Add(new ItemData {
                itemId = "outfit_f_enchantress", displayName = "Enchantress Set",
                description = "Shimmering violet gown, gem-encrusted crown, and a glowing staff prop.",
                category = ItemCategory.OutfitSet, genderTarget = GenderTarget.FemaleOnly,
                velPrice = 120, levelRequired = 8 });

            items.Add(new ItemData {
                itemId = "outfit_f_tropicana", displayName = "Tropicana Beach Set",
                description = "Tropical print bikini, sarong wrap, and shell-beaded flip flops.",
                category = ItemCategory.OutfitSet, genderTarget = GenderTarget.FemaleOnly,
                velPrice = 40, levelRequired = 3 });

            items.Add(new ItemData {
                itemId = "outfit_f_midnight", displayName = "Midnight Gothic Set",
                description = "Lace gothic dress, studded ankle boots, velvet choker. Dark and striking.",
                category = ItemCategory.OutfitSet, genderTarget = GenderTarget.FemaleOnly,
                velPrice = 95, levelRequired = 10 });

            items.Add(new ItemData {
                itemId = "outfit_f_empress", displayName = "Empress Royalty Set",
                description = "Sweeping gold ball gown, diamond tiara, and elbow-length satin gloves.",
                category = ItemCategory.OutfitSet, genderTarget = GenderTarget.FemaleOnly,
                velPrice = 200, levelRequired = 15 });

            items.Add(new ItemData {
                itemId = "outfit_f_urban_queen", displayName = "Urban Queen Streetwear",
                description = "Oversized hoodie, biker shorts, fresh air-force kicks. Street credibility.",
                category = ItemCategory.OutfitSet, genderTarget = GenderTarget.FemaleOnly,
                velPrice = 65, levelRequired = 4 });

            items.Add(new ItemData {
                itemId = "outfit_f_cultural_gem", displayName = "Cultural Gem Set",
                description = "Embroidered kimono with obi sash. Graceful, traditional, timeless.",
                category = ItemCategory.OutfitSet, genderTarget = GenderTarget.FemaleOnly,
                velPrice = 130, levelRequired = 12 });

            items.Add(new ItemData {
                itemId = "outfit_f_frost_queen", displayName = "Frost Queen Winter Set",
                description = "Faux-fur longcoat, knee-high snow boots, and crystal earmuffs.",
                category = ItemCategory.OutfitSet, genderTarget = GenderTarget.FemaleOnly,
                velPrice = 110, levelRequired = 10 });

            items.Add(new ItemData {
                itemId = "outfit_f_neon_rave", displayName = "Neon Rave Festival Set",
                description = "Holographic crop top, LED-trim hot pants, glow-in-dark platform boots.",
                category = ItemCategory.OutfitSet, genderTarget = GenderTarget.FemaleOnly,
                velPrice = 140, levelRequired = 14 });

            items.Add(new ItemData {
                itemId = "outfit_f_forest_witch", displayName = "Forest Witch Set",
                description = "Mossy-green layered dress, bark-texture boots, flower crown headband.",
                category = ItemCategory.OutfitSet, genderTarget = GenderTarget.FemaleOnly,
                velPrice = 105, levelRequired = 9 });

            items.Add(new ItemData {
                itemId = "outfit_f_80s_diva", displayName = "80s Diva Retro Set",
                description = "Neon animal-print jumpsuit, platform heels, statement shoulder pads.",
                category = ItemCategory.OutfitSet, genderTarget = GenderTarget.FemaleOnly,
                velPrice = 85, levelRequired = 7 });

            items.Add(new ItemData {
                itemId = "outfit_f_red_carpet", displayName = "Red Carpet Gown",
                description = "Scarlet strapless gown with pearl drop earrings and silver stilettos.",
                category = ItemCategory.OutfitSet, genderTarget = GenderTarget.FemaleOnly,
                velPrice = 220, levelRequired = 20 });

            items.Add(new ItemData {
                itemId = "outfit_f_cyber_vixen", displayName = "Cyber Vixen Sci-Fi Set",
                description = "Chromatic body armour, LED visor, magnetic platform boots. Future is now.",
                category = ItemCategory.OutfitSet, genderTarget = GenderTarget.FemaleOnly,
                velPrice = 250, levelRequired = 25 });

            items.Add(new ItemData {
                itemId = "outfit_f_cherry_blossom", displayName = "Cherry Blossom Set",
                description = "Pastel pink co-ord set with sakura embroidery and matching ballet flats.",
                category = ItemCategory.OutfitSet, genderTarget = GenderTarget.FemaleOnly,
                velPrice = 70, levelRequired = 5 });

            items.Add(new ItemData {
                itemId = "outfit_f_desert_rose", displayName = "Desert Rose Boho Set",
                description = "Terracotta wrap dress, fringe sandals, and layered turquoise necklaces.",
                category = ItemCategory.OutfitSet, genderTarget = GenderTarget.FemaleOnly,
                velPrice = 80, levelRequired = 6 });

            items.Add(new ItemData {
                itemId = "outfit_f_mermaid_dream", displayName = "Mermaid Dream Set",
                description = "Iridescent scale-print bodycon dress with seashell hairpiece and bare feet.",
                category = ItemCategory.OutfitSet, genderTarget = GenderTarget.FemaleOnly,
                velPrice = 160, levelRequired = 18 });

            // ─── OUTFIT SETS — MALE ───────────────────────────────────────────

            items.Add(new ItemData {
                itemId = "outfit_m_street_chill", displayName = "Street Chill Set",
                description = "Classic white tee, slim jeans, and fresh white sneakers. Low-key stylish.",
                category = ItemCategory.OutfitSet, genderTarget = GenderTarget.MaleOnly,
                velPrice = 40, levelRequired = 1 });

            items.Add(new ItemData {
                itemId = "outfit_m_gym_king", displayName = "Gym King Sporty Set",
                description = "Fitted tank top, compression shorts, and performance running shoes.",
                category = ItemCategory.OutfitSet, genderTarget = GenderTarget.MaleOnly,
                velPrice = 50, levelRequired = 2 });

            items.Add(new ItemData {
                itemId = "outfit_m_sharp_suit", displayName = "Sharp Suit Set",
                description = "Charcoal slim-fit suit, silk tie, and Italian leather oxford shoes.",
                category = ItemCategory.OutfitSet, genderTarget = GenderTarget.MaleOnly,
                velPrice = 80, levelRequired = 5 });

            items.Add(new ItemData {
                itemId = "outfit_m_warrior", displayName = "Epic Warrior Set",
                description = "Plate armour with crimson cape, visor helmet, and decorative sword prop.",
                category = ItemCategory.OutfitSet, genderTarget = GenderTarget.MaleOnly,
                velPrice = 130, levelRequired = 10 });

            items.Add(new ItemData {
                itemId = "outfit_m_shore_king", displayName = "Shore King Beach Set",
                description = "Board shorts in sunset print, rope sandals, and aviator sunglasses.",
                category = ItemCategory.OutfitSet, genderTarget = GenderTarget.MaleOnly,
                velPrice = 45, levelRequired = 3 });

            items.Add(new ItemData {
                itemId = "outfit_m_dark_phantom", displayName = "Dark Phantom Gothic Set",
                description = "Matte black leather jacket, ripped jeans, steel-toe boots. Zero compromise.",
                category = ItemCategory.OutfitSet, genderTarget = GenderTarget.MaleOnly,
                velPrice = 95, levelRequired = 8 });

            items.Add(new ItemData {
                itemId = "outfit_m_emperor", displayName = "Emperor Royalty Set",
                description = "Embroidered royal robe, jewelled crown, and carved sceptre.",
                category = ItemCategory.OutfitSet, genderTarget = GenderTarget.MaleOnly,
                velPrice = 200, levelRequired = 15 });

            items.Add(new ItemData {
                itemId = "outfit_m_hypebeast", displayName = "Hypebeast Streetwear",
                description = "Oversized branded hoodie, cargo joggers, rare colourway high-tops.",
                category = ItemCategory.OutfitSet, genderTarget = GenderTarget.MaleOnly,
                velPrice = 70, levelRequired = 4 });

            items.Add(new ItemData {
                itemId = "outfit_m_cultural_pride", displayName = "Cultural Pride Set",
                description = "Flowing agbada robe with embroidered trim. Rich, dignified, vibrant.",
                category = ItemCategory.OutfitSet, genderTarget = GenderTarget.MaleOnly,
                velPrice = 130, levelRequired = 12 });

            items.Add(new ItemData {
                itemId = "outfit_m_arctic_explorer", displayName = "Arctic Explorer Winter Set",
                description = "Insulated parka, snow boots with fur trim, and explorer's wool beanie.",
                category = ItemCategory.OutfitSet, genderTarget = GenderTarget.MaleOnly,
                velPrice = 110, levelRequired = 10 });

            items.Add(new ItemData {
                itemId = "outfit_m_bass_drop", displayName = "Bass Drop Festival Set",
                description = "Reflective silver jacket, flared LED trousers, custom chain sneakers.",
                category = ItemCategory.OutfitSet, genderTarget = GenderTarget.MaleOnly,
                velPrice = 140, levelRequired = 14 });

            items.Add(new ItemData {
                itemId = "outfit_m_forest_ranger", displayName = "Forest Ranger Set",
                description = "Tactical vest over henley, cargo pants, rugged leather boots, bandana.",
                category = ItemCategory.OutfitSet, genderTarget = GenderTarget.MaleOnly,
                velPrice = 100, levelRequired = 9 });

            items.Add(new ItemData {
                itemId = "outfit_m_disco_king", displayName = "Disco King Retro Set",
                description = "Satin flared suit in electric blue, platform heels, gold chains.",
                category = ItemCategory.OutfitSet, genderTarget = GenderTarget.MaleOnly,
                velPrice = 85, levelRequired = 7 });

            items.Add(new ItemData {
                itemId = "outfit_m_black_tie", displayName = "Black Tie Tuxedo",
                description = "Classic tuxedo, white dress shirt, satin bow tie, patent leather shoes.",
                category = ItemCategory.OutfitSet, genderTarget = GenderTarget.MaleOnly,
                velPrice = 220, levelRequired = 20 });

            items.Add(new ItemData {
                itemId = "outfit_m_cyber_samurai", displayName = "Cyber Samurai Sci-Fi Set",
                description = "Carbon fibre armour, glowing katana prop, retractable visor helmet.",
                category = ItemCategory.OutfitSet, genderTarget = GenderTarget.MaleOnly,
                velPrice = 250, levelRequired = 25 });

            items.Add(new ItemData {
                itemId = "outfit_m_denim_outlaw", displayName = "Denim Outlaw Set",
                description = "Double denim jacket and jeans, cowboy boots, and a dusty hat.",
                category = ItemCategory.OutfitSet, genderTarget = GenderTarget.MaleOnly,
                velPrice = 65, levelRequired = 4 });

            items.Add(new ItemData {
                itemId = "outfit_m_tropicool", displayName = "TropiCool Resort Set",
                description = "Linen open-button shirt, tailored swim shorts, leather loafers.",
                category = ItemCategory.OutfitSet, genderTarget = GenderTarget.MaleOnly,
                velPrice = 60, levelRequired = 4 });

            items.Add(new ItemData {
                itemId = "outfit_m_stealth_ninja", displayName = "Shadow Ninja Set",
                description = "Jet-black shinobi wrap, tabi boots, throwing-star belt accessory.",
                category = ItemCategory.OutfitSet, genderTarget = GenderTarget.MaleOnly,
                velPrice = 175, levelRequired = 18 });

            // ─── UNISEX OUTFIT SETS ───────────────────────────────────────────

            items.Add(new ItemData {
                itemId = "outfit_u_astronaut", displayName = "Space Explorer Suit",
                description = "Full EVA spacesuit with reflective visor and mission patch.",
                category = ItemCategory.OutfitSet, genderTarget = GenderTarget.All,
                velPrice = 180, levelRequired = 20 });

            items.Add(new ItemData {
                itemId = "outfit_u_pirate", displayName = "Pirate Captain Set",
                description = "Tricorn hat, velvet coat, knee-high boots, and a flintlock prop.",
                category = ItemCategory.OutfitSet, genderTarget = GenderTarget.All,
                velPrice = 120, levelRequired = 12 });

            items.Add(new ItemData {
                itemId = "outfit_u_viking", displayName = "Viking Berserker Set",
                description = "Fur-trimmed leather armour, horned helm, and rune-carved axe prop.",
                category = ItemCategory.OutfitSet, genderTarget = GenderTarget.All,
                velPrice = 145, levelRequired = 15 });

            items.Add(new ItemData {
                itemId = "outfit_u_cowboy", displayName = "Wild West Cowboy Set",
                description = "Denim shirt, chaps, Stetson hat, and a lasso prop. Yeehaw.",
                category = ItemCategory.OutfitSet, genderTarget = GenderTarget.All,
                velPrice = 90, levelRequired = 8 });

            items.Add(new ItemData {
                itemId = "outfit_u_knight", displayName = "Silver Knight Armour",
                description = "Full plate-mail with plumed helm and jousting lance prop.",
                category = ItemCategory.OutfitSet, genderTarget = GenderTarget.All,
                velPrice = 200, levelRequired = 25 });

            items.Add(new ItemData {
                itemId = "outfit_u_chef", displayName = "Master Chef Set",
                description = "Tall chef's hat, pristine double-breasted coat, checked trousers.",
                category = ItemCategory.OutfitSet, genderTarget = GenderTarget.All,
                velPrice = 55, levelRequired = 3 });

            items.Add(new ItemData {
                itemId = "outfit_u_detective", displayName = "Detective Set",
                description = "Trench coat, fedora, magnifying glass prop. Every outfit tells a story.",
                category = ItemCategory.OutfitSet, genderTarget = GenderTarget.All,
                velPrice = 75, levelRequired = 6 });

            items.Add(new ItemData {
                itemId = "outfit_u_superhero", displayName = "Veloria Hero Suit",
                description = "Cape, mask, and emblem bodysuit. Be the hero of your own world.",
                category = ItemCategory.OutfitSet, genderTarget = GenderTarget.All,
                velPrice = 240, levelRequired = 30 });

            // ─── HATS ─────────────────────────────────────────────────────────
            // 20 hats

            string[] hats = {
                "hat_baseball_white",    "Classic White Cap",         "Clean white snapback.",                       "25",
                "hat_beanie_red",        "Crimson Beanie",            "Cosy red knit beanie with a pom-pom.",        "20",
                "hat_sun_hat",           "Straw Sun Hat",             "Wide brim for the beach.",                    "18",
                "hat_fedora_black",      "Black Fedora",              "Timeless black felt fedora.",                 "30",
                "hat_cowboy_brown",      "Cowboy Hat",                "Weather-beaten leather Stetson.",             "35",
                "hat_bucket_camo",       "Camo Bucket Hat",           "Woodland camo bucket hat.",                   "22",
                "hat_beret_beret",       "Parisian Beret",            "Slate grey wool beret.",                      "28",
                "hat_cap_trucker",       "Trucker Mesh Cap",          "Retro mesh-back trucker cap.",                "20",
                "hat_crown_silver",      "Silver Princess Crown",     "Sparkling silver tiara.",                     "60",
                "hat_crown_gold",        "Gold Emperor Crown",        "Heavy gold crown with gemstones.",            "80",
                "hat_beanie_stripe",     "Striped Beanie",            "Rainbow striped knit beanie.",                "22",
                "hat_top_hat",           "Velvet Top Hat",            "Formal black velvet top hat.",                "45",
                "hat_backwards_cap",     "Backwards Cap",             "Streetwear staple, worn backwards.",          "18",
                "hat_witch_hat",         "Pointy Witch Hat",          "Dark purple conical witch hat.",              "40",
                "hat_hard_hat",          "Safety Hard Hat",           "Construction safety helmet. Orange.",         "15",
                "hat_headphones",        "DJ Headphones",             "Studio headphones worn as a crown.",          "55",
                "hat_floral_crown",      "Floral Crown",              "Fresh wildflower crown.",                     "35",
                "hat_snapback_veloria",  "Veloria Snapback",          "Official Veloria branded cap.",               "30",
                "hat_samurai_helm",      "Samurai Helmet",            "Lacquered red samurai kabuto.",               "90",
                "hat_pilot_cap",         "Pilot Cap & Goggles",       "Vintage leather pilot cap with goggles.",     "65",
            };

            for (int i = 0; i < hats.Length; i += 4)
                items.Add(new ItemData {
                    itemId = hats[i], displayName = hats[i+1], description = hats[i+2],
                    category = ItemCategory.Hat, velPrice = int.Parse(hats[i+3]) });

            // ─── GLASSES ──────────────────────────────────────────────────────
            // 15 glasses

            string[] glasses = {
                "glasses_aviator_gold",   "Gold Aviator",          "Classic gold-frame aviators.",             "30",
                "glasses_round_tortoise", "Round Tortoiseshell",   "Vintage round tortoiseshell frames.",      "28",
                "glasses_cat_eye",        "Cat Eye Frames",        "Dramatic cat-eye silhouette.",             "32",
                "glasses_sporty_wrap",    "Sport Wrap Shades",     "Wraparound sport sunglasses.",             "25",
                "glasses_heart_pink",     "Pink Heart Glasses",    "Y2K pink heart-shaped frames.",            "22",
                "glasses_rectangular",    "Slim Rectangle Frames", "Minimalist slim rectangle glasses.",       "26",
                "glasses_oversized",      "Oversized Glamour",     "Huge glamour sunglasses, 70s inspired.",   "35",
                "glasses_visor",          "Cyber Visor",           "Full-face reflective cyber visor.",        "55",
                "glasses_monocle",        "Gold Monocle",          "Old-world gold monocle.",                  "40",
                "glasses_neon_blue",      "Neon Blue Shades",      "Electric blue neon frames.",               "28",
                "glasses_ski_goggles",    "Ski Goggles",           "Tinted mountain ski goggles.",             "38",
                "glasses_half_rim",       "Half-Rim Classics",     "Sophisticated half-rim specs.",            "24",
                "glasses_round_rainbow",  "Rainbow Round",         "Translucent rainbow tinted lenses.",       "30",
                "glasses_dive_mask",      "Dive Mask",             "Crystal-clear dive mask.",                 "20",
                "glasses_star_shaped",    "Star-Shaped Shades",    "Funky star-shaped festival glasses.",      "26",
            };

            for (int i = 0; i < glasses.Length; i += 4)
                items.Add(new ItemData {
                    itemId = glasses[i], displayName = glasses[i+1], description = glasses[i+2],
                    category = ItemCategory.Glasses, velPrice = int.Parse(glasses[i+3]) });

            // ─── NECKLACES / JEWELLERY ────────────────────────────────────────

            string[] necklaces = {
                "neck_gold_chain",       "Gold Chain",          "Heavy Cuban-link gold chain.",               "45",
                "neck_pearl_strand",     "Pearl Strand",        "Elegant triple-strand pearl necklace.",      "55",
                "neck_crystal_pendant",  "Crystal Pendant",     "Amethyst crystal on a silver chain.",        "40",
                "neck_choker_velvet",    "Velvet Choker",       "Dark velvet choker with a silver charm.",    "25",
                "neck_layered_gold",     "Layered Gold Set",    "Three layered fine gold chains.",            "60",
                "neck_cross_silver",     "Silver Cross",        "Polished silver cross pendant.",             "30",
                "neck_beaded_tribal",    "Tribal Bead Necklace","Colourful multi-strand tribal beads.",       "35",
                "neck_diamond_pendant",  "Diamond Drop",        "Brilliant-cut diamond drop pendant.",        "120",
                "neck_heartlocket",      "Heart Locket",        "Gold heart locket — add a custom photo.",    "50",
                "neck_shell_beads",      "Shell Bead Necklace", "Beach-vibes shell and bone bead strand.",    "20",
            };

            for (int i = 0; i < necklaces.Length; i += 4)
                items.Add(new ItemData {
                    itemId = necklaces[i], displayName = necklaces[i+1], description = necklaces[i+2],
                    category = ItemCategory.Necklace, velPrice = int.Parse(necklaces[i+3]) });

            // ─── BACKPACKS ────────────────────────────────────────────────────

            string[] bags = {
                "bag_school_blue",      "Blue School Bag",       "Classic blue canvas school backpack.",    "20",
                "bag_hiker_olive",      "Olive Hiker Pack",      "Sturdy olive hiking pack with straps.",   "35",
                "bag_mini_pink",        "Mini Crossbody Pink",   "Tiny pink crossbody mini-bag.",           "28",
                "bag_military",         "Military Tactical Pack","Multi-pocket military tactical rucksack.","45",
                "bag_luxury_gold",      "Luxury Gold Tote",      "Designer gold-clasp luxury tote bag.",    "90",
                "bag_transparent",      "Clear Transparent Bag", "Trendy transparent PVC backpack.",        "32",
                "bag_duffel_black",     "Black Duffel",          "Gym-ready black duffel bag.",             "38",
                "bag_anime_plush",      "Anime Plush Backpack",  "Cute plush animal-shaped backpack.",      "40",
                "bag_veloria_limited",  "Veloria Edition Bag",   "Limited edition Veloria branded bag.",    "80",
                "bag_explorer_brown",   "Explorer's Satchel",    "Weathered brown leather satchel.",        "55",
            };

            for (int i = 0; i < bags.Length; i += 4)
                items.Add(new ItemData {
                    itemId = bags[i], displayName = bags[i+1], description = bags[i+2],
                    category = ItemCategory.Backpack, velPrice = int.Parse(bags[i+3]) });

            // ─── FURNITURE — COZY STYLE ───────────────────────────────────────

            string[] cozy = {
                "furn_cozy_bed",          "Patchwork Quilt Bed",     "Hand-stitched patchwork quilt over a pine frame.",          "FurnitureCozy", "50",
                "furn_cozy_sofa",         "Plaid Reading Sofa",      "Deep tartan sofa with throw cushions.",                     "FurnitureCozy", "45",
                "furn_cozy_table",        "Farmhouse Dining Table",  "Distressed oak farmhouse dining table.",                    "FurnitureCozy", "35",
                "furn_cozy_lamp",         "Edison Bulb Floor Lamp",  "Warm Edison-bulb floor lamp on a brass stand.",             "FurnitureCozy", "20",
                "furn_cozy_rug",          "Braided Oval Rug",        "Hand-braided oval jute rug in earthy tones.",               "FurnitureCozy", "18",
                "furn_cozy_fireplace",    "Stone Fireplace",         "Crackling stone fireplace with mantelpiece.",               "FurnitureCozy", "80",
                "furn_cozy_bookshelf",    "Overflowing Bookshelf",   "Packed wooden shelves bursting with colourful books.",      "FurnitureCozy", "40",
                "furn_cozy_kitchen",      "Cottage Kitchen Counter", "Terracotta-tiled cottage kitchen with hanging herbs.",      "FurnitureCozy", "70",
                "furn_cozy_armchair",     "Grandma's Armchair",      "Plush floral armchair with a footstool.",                   "FurnitureCozy", "30",
                "furn_cozy_wallpaper",    "Floral Wallpaper",        "Vintage rose-sprig wallpaper for your walls.",              "FurnitureCozy", "15",
            };

            for (int i = 0; i < cozy.Length; i += 5)
                items.Add(new ItemData {
                    itemId = cozy[i], displayName = cozy[i+1], description = cozy[i+2],
                    category = (ItemCategory)System.Enum.Parse(typeof(ItemCategory), cozy[i+3]),
                    velPrice = int.Parse(cozy[i+4]) });

            // ─── FURNITURE — MODERN STYLE ─────────────────────────────────────

            string[] modern = {
                "furn_mod_bed",       "Platform Bed",           "Low-profile concrete-look platform bed.",              "FurnitureModern","55",
                "furn_mod_sofa",      "Modular L-Sofa",         "Grey modular L-shaped sofa.",                          "FurnitureModern","65",
                "furn_mod_table",     "Glass Dining Table",     "Tempered glass table with chrome legs.",               "FurnitureModern","45",
                "furn_mod_lamp",      "Arc Floor Lamp",         "Sleek white arc floor lamp.",                          "FurnitureModern","30",
                "furn_mod_tv",        "Wallmount Smart TV",     "Wall-mounted 80\" smart TV.",                          "FurnitureModern","90",
                "furn_mod_kitchen",   "Marble Island Kitchen",  "Polished marble kitchen island with integrated sink.", "FurnitureModern","120",
                "furn_mod_plant",     "Monstera Plant",         "Large tropical monstera in a white ceramic pot.",      "FurnitureModern","18",
                "furn_mod_rug",       "Geometric Wool Rug",     "Black and white geometric pattern rug.",               "FurnitureModern","25",
                "furn_mod_gaming",    "Gaming Setup",           "Dual-monitor gaming desk with RGB strips.",            "FurnitureModern","100",
                "furn_mod_wardrobe",  "Walk-In Wardrobe",       "Glass-door walk-in wardrobe with lighting.",           "FurnitureModern","80",
            };

            for (int i = 0; i < modern.Length; i += 5)
                items.Add(new ItemData {
                    itemId = modern[i], displayName = modern[i+1], description = modern[i+2],
                    category = (ItemCategory)System.Enum.Parse(typeof(ItemCategory), modern[i+3]),
                    velPrice = int.Parse(modern[i+4]) });

            // ─── FURNITURE — RUSTIC STYLE ─────────────────────────────────────

            string[] rustic = {
                "furn_rus_bed",       "Barn Wood Bed",          "Solid reclaimed barn-wood bed frame.",           "FurnitureRustic","48",
                "furn_rus_sofa",      "Leather Chesterfield",   "Tufted brown leather Chesterfield sofa.",        "FurnitureRustic","70",
                "furn_rus_table",     "Butcher Block Table",    "Heavy maple butcher-block dining table.",        "FurnitureRustic","42",
                "furn_rus_lamp",      "Lantern Wall Sconce",    "Iron lantern wall sconce with candle flame.",    "FurnitureRustic","22",
                "furn_rus_fireplace", "Brick Fireplace",        "Red brick fireplace with cast iron grate.",      "FurnitureRustic","75",
                "furn_rus_shelving",  "Pipe Shelving Unit",     "Industrial iron pipe and wood shelving unit.",   "FurnitureRustic","38",
                "furn_rus_barndoor",  "Sliding Barn Door",      "Reclaimed wood sliding barn door.",              "FurnitureRustic","55",
                "furn_rus_trough",    "Watering Trough Bath",   "Vintage galvanised trough repurposed as bath.",  "FurnitureRustic","65",
                "furn_rus_anvil",     "Blacksmith Anvil Decor", "Decorative anvil display piece.",                "FurnitureRustic","30",
                "furn_rus_haystack",  "Decorative Hay Bales",   "Stacked hay bale room divider.",                 "FurnitureRustic","20",
            };

            for (int i = 0; i < rustic.Length; i += 5)
                items.Add(new ItemData {
                    itemId = rustic[i], displayName = rustic[i+1], description = rustic[i+2],
                    category = (ItemCategory)System.Enum.Parse(typeof(ItemCategory), rustic[i+3]),
                    velPrice = int.Parse(rustic[i+4]) });

            // ─── FURNITURE — ROYAL STYLE ──────────────────────────────────────

            string[] royal = {
                "furn_roy_bed",       "Royal Four-Poster Bed",   "Gold-canopy four-poster with silk drapes.",     "FurnitureRoyal","150",
                "furn_roy_sofa",      "Throne Settee",           "Velvet settee with gold carved frame.",         "FurnitureRoyal","130",
                "furn_roy_table",     "Banquet Table",           "Long mahogany banquet table with candelabra.",  "FurnitureRoyal","120",
                "furn_roy_chandelier","Crystal Chandelier",      "Cascading crystal chandelier centrepiece.",     "FurnitureRoyal","200",
                "furn_roy_throne",    "Monarch's Throne",        "Ornate jewelled throne. Sit like royalty.",     "FurnitureRoyal","250",
                "furn_roy_armour",    "Knight Armour Stand",     "Decorative full plate-armour display stand.",   "FurnitureRoyal","90",
                "furn_roy_portrait",  "Royal Oil Portrait",      "Your custom portrait in a gilt frame.",         "FurnitureRoyal","70",
                "furn_roy_tapestry",  "Veloria Crest Tapestry",  "Hand-woven wall tapestry with Veloria crest.",  "FurnitureRoyal","60",
                "furn_roy_vase",      "Imperial Porcelain Vase", "Hand-painted Chinese porcelain floor vase.",    "FurnitureRoyal","55",
                "furn_roy_fountain",  "Indoor Garden Fountain",  "Marble indoor fountain with live koi fish.",    "FurnitureRoyal","300",
            };

            for (int i = 0; i < royal.Length; i += 5)
                items.Add(new ItemData {
                    itemId = royal[i], displayName = royal[i+1], description = royal[i+2],
                    category = (ItemCategory)System.Enum.Parse(typeof(ItemCategory), royal[i+3]),
                    velPrice = int.Parse(royal[i+4]) });

            // ─── FURNITURE — FUTURISTIC / SCI-FI STYLE ────────────────────────

            string[] future = {
                "furn_fut_bed",       "Hover Pod Bed",           "Levitating sleep pod with plasma glow.",          "FurnitureFuturistic","180",
                "furn_fut_sofa",      "Zero-G Lounge Sofa",      "Antigravity foam sofa with LED base.",            "FurnitureFuturistic","160",
                "furn_fut_table",     "Holographic Table",       "Clear glass table with embedded holodisplay.",    "FurnitureFuturistic","200",
                "furn_fut_lamp",      "Plasma Arc Lamp",         "Tesla-coil plasma arc desk lamp.",                "FurnitureFuturistic","80",
                "furn_fut_tv",        "Neural Projector Screen", "360° holographic projection screen.",             "FurnitureFuturistic","250",
                "furn_fut_kitchen",   "Nano Fabricator Kitchen", "Auto-cooking molecular kitchen unit.",            "FurnitureFuturistic","300",
                "furn_fut_pod",       "Cryo Sleep Pod",          "Decorative cryo-stasis pod.",                     "FurnitureFuturistic","140",
                "furn_fut_robot",     "Robot Butler Decor",      "Cute decorative robot companion.",                "FurnitureFuturistic","120",
                "furn_fut_warp_door", "Warp Gate Door",          "Glowing portal door frame decoration.",           "FurnitureFuturistic","160",
                "furn_fut_aquarium",  "Cosmic Aquarium",         "Zero-G fish tank with bioluminescent aliens.",    "FurnitureFuturistic","220",
            };

            for (int i = 0; i < future.Length; i += 5)
                items.Add(new ItemData {
                    itemId = future[i], displayName = future[i+1], description = future[i+2],
                    category = (ItemCategory)System.Enum.Parse(typeof(ItemCategory), future[i+3]),
                    velPrice = int.Parse(future[i+4]) });

            return items;
        }
    }
}
