using UnityEngine;

namespace Veloria.World
{
    public enum BiomeType { Village, Beach, Highlands, Underground, Sky }

    [CreateAssetMenu(fileName = "ZoneConfig", menuName = "Veloria/Zone Config")]
    public class ZoneConfig : ScriptableObject
    {
        [Header("Identity")]
        public string   zoneId;
        public string   displayName;
        public string   description;
        public string   sceneName;

        [Header("Progression")]
        public int      levelRequired    = 0;
        public int      recommendedLevel = 0;

        [Header("Biome")]
        public BiomeType biomeType;
        public Sprite    mapPreviewSprite;
        public Color     mapTintColor     = Color.white;

        [Header("Rewards")]
        public int      xpBonusOnDiscover = 50;
        public int      velsBonusOnDiscover = 10;

        [Header("Vehicles Allowed")]
        public bool allowBikes       = true;
        public bool allowWaterCraft  = false;
        public bool allowAircraft    = false;

        [Header("Exclusive Content")]
        [TextArea] public string exclusiveLoot;    // Comma-separated item IDs available only here
        public string[]  exclusiveFishSpecies;
        public string[]  exclusiveGemTypes;
    }
}
