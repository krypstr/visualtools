using System;
using System.Collections.Generic;
using UnityEngine;

namespace Veloria.Core
{
    [Serializable]
    public class PlayerData
    {
        // Identity
        public string playerName        = "Explorer";
        public string playerId          = "";          // GUID assigned on first launch
        public string lastLoginDate     = "";
        public int    consecutiveLoginDays = 0;

        // Progression
        public int    level             = 1;
        public int    xp               = 0;
        public int    velBalance        = 50;          // Starter Vels
        public int    totalVelsEarned   = 0;
        public int    totalVelsSpent    = 0;

        // Position (last zone + coords)
        public string currentZone       = "StarterVillage";
        public Vector3Serializable lastPosition = new Vector3Serializable(0, 0, 0);

        // Avatar
        public AvatarConfig avatar      = new AvatarConfig();

        // Inventory & ownership
        public List<string> ownedItemIds       = new List<string>();
        public List<string> ownedVehicleIds    = new List<string>();
        public List<string> ownedOutfitIds     = new List<string>();
        public string       equippedOutfitId   = "";
        public string       equippedVehicleId  = "";

        // Home
        public List<PlacedFurniture> homeFurniture = new List<PlacedFurniture>();
        public int homeRoomLevel = 1;   // 1 = small, 2 = medium, 3 = large, 4 = mansion

        // Hobbies
        public List<GardenPlotSave>  gardenPlots       = new List<GardenPlotSave>();
        public List<FishCatchSave>   fishCatches        = new List<FishCatchSave>();
        public int fishingLevel      = 1;
        public int gardeningLevel    = 1;
        public int miningLevel       = 1;

        // Skills
        public List<string> unlockedSkillNodes = new List<string>();

        // Quests
        public List<string> completedQuestIds  = new List<string>();
        public List<string> activeQuestIds     = new List<string>();

        // Ad reward log
        public List<AdRewardLogEntry> adLog    = new List<AdRewardLogEntry>();

        public static int XpForLevel(int level)
        {
            return Mathf.RoundToInt(100 * Mathf.Pow(level, 1.4f));
        }

        public bool TryLevelUp()
        {
            int needed = XpForLevel(level);
            if (xp >= needed)
            {
                xp -= needed;
                level++;
                return true;
            }
            return false;
        }

        public void EnsurePlayerId()
        {
            if (string.IsNullOrEmpty(playerId))
                playerId = Guid.NewGuid().ToString();
        }
    }

    [Serializable]
    public class AvatarConfig
    {
        public string gender        = "unset";   // "male" | "female" | "nonbinary"
        public int    skinToneIndex = 0;         // 0–9
        public int    hairStyleIndex = 0;
        public int    hairColorIndex = 0;
        public int    eyeColorIndex  = 0;
        public int    facePreset     = 0;
        public string bodyType       = "average"; // "slim" | "average" | "athletic" | "curvy"

        // Accessories
        public string hatId          = "";
        public string glassesId      = "";
        public string necklaceId     = "";
        public string backpackId     = "";
    }

    [Serializable]
    public class PlacedFurniture
    {
        public string itemId;
        public Vector3Serializable position;
        public float rotation;
        public int   roomIndex;
    }

    [Serializable]
    public class GardenPlotSave
    {
        public int    plotIndex;
        public string state;        // "empty" | "planted" | "growing" | "ready"
        public string seedItemId;
        public string plantedAt;    // ISO date string
    }

    [Serializable]
    public class FishCatchSave
    {
        public string species;
        public float  sizeMeters;
        public int    velValue;
        public string caughtAt;
        public string zone;
    }

    [Serializable]
    public class AdRewardLogEntry
    {
        public string adType;       // "rewarded" | "banner_bonus"
        public int    velsEarned;
        public string timestamp;
    }

    [Serializable]
    public class Vector3Serializable
    {
        public float x, y, z;
        public Vector3Serializable(float x, float y, float z) { this.x = x; this.y = y; this.z = z; }
        public Vector3 ToVector3() => new Vector3(x, y, z);
        public static Vector3Serializable From(Vector3 v) => new Vector3Serializable(v.x, v.y, v.z);
    }
}
