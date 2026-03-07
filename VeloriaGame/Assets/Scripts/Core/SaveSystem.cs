using UnityEngine;
using System.IO;

namespace Veloria.Core
{
    public static class SaveSystem
    {
        private static string SavePath => Path.Combine(Application.persistentDataPath, "veloria_save.json");

        public static void Save(PlayerData data)
        {
            try
            {
                data.EnsurePlayerId();
                string json = JsonUtility.ToJson(data, prettyPrint: true);
                File.WriteAllText(SavePath, json);
                Debug.Log($"[SaveSystem] Saved to {SavePath}");
            }
            catch (System.Exception e)
            {
                Debug.LogError($"[SaveSystem] Save failed: {e.Message}");
            }
        }

        public static PlayerData Load()
        {
            if (!File.Exists(SavePath))
            {
                Debug.Log("[SaveSystem] No save found — creating new PlayerData.");
                var fresh = new PlayerData();
                fresh.EnsurePlayerId();
                // Give starter owned items
                fresh.ownedVehicleIds.Add("vehicle_bicycle");
                fresh.equippedVehicleId = "vehicle_bicycle";
                Save(fresh);
                return fresh;
            }

            try
            {
                string json = File.ReadAllText(SavePath);
                var data = JsonUtility.FromJson<PlayerData>(json);
                data.EnsurePlayerId();
                Debug.Log($"[SaveSystem] Loaded save for '{data.playerName}' Lv{data.level}");
                return data;
            }
            catch (System.Exception e)
            {
                Debug.LogError($"[SaveSystem] Load failed: {e.Message} — returning fresh data.");
                return new PlayerData();
            }
        }

        public static void DeleteSave()
        {
            if (File.Exists(SavePath))
            {
                File.Delete(SavePath);
                Debug.Log("[SaveSystem] Save deleted.");
            }
        }
    }
}
