using UnityEngine;
using System.Collections.Generic;
using System.Linq;
using Veloria.Core;

namespace Veloria.World
{
    public class ZoneManager : MonoBehaviour
    {
        [Header("All Zones (assign in Inspector)")]
        public ZoneConfig[] allZones;

        private HashSet<string> _discoveredZones = new HashSet<string>();

        void Start()
        {
            // Pre-populate discovered zones from player level
            RefreshZoneAccess();
            EventBus.Subscribe(GameEvent.PlayerLevelUp, _ => RefreshZoneAccess());
        }

        void OnDestroy()
        {
            EventBus.Unsubscribe(GameEvent.PlayerLevelUp, _ => RefreshZoneAccess());
        }

        public bool IsZoneUnlocked(string zoneId)
        {
            var cfg = GetConfig(zoneId);
            if (cfg == null) return false;
            return GameManager.Instance.Player.level >= cfg.levelRequired;
        }

        public ZoneConfig GetConfig(string zoneId)
            => allZones.FirstOrDefault(z => z.zoneId == zoneId);

        public List<ZoneConfig> GetAllZones() => allZones.ToList();

        public List<ZoneConfig> GetUnlockedZones()
            => allZones.Where(z => IsZoneUnlocked(z.zoneId)).ToList();

        public List<ZoneConfig> GetLockedZones()
            => allZones.Where(z => !IsZoneUnlocked(z.zoneId)).ToList();

        public void TravelToZone(string zoneId)
        {
            if (!IsZoneUnlocked(zoneId))
            {
                EventBus.Emit(GameEvent.ZoneLocked, zoneId);
                return;
            }

            var cfg = GetConfig(zoneId);
            if (cfg == null) return;

            GameManager.Instance.Player.currentZone = zoneId;
            SaveSystem.Save(GameManager.Instance.Player);

            if (!_discoveredZones.Contains(zoneId))
            {
                _discoveredZones.Add(zoneId);
                GameManager.Instance.Currency.AddVels(cfg.velsBonusOnDiscover, $"Discover {cfg.displayName}");
                GetComponent<Player.PlayerStats>()?.AddXP(cfg.xpBonusOnDiscover);
                EventBus.Emit(GameEvent.ZoneUnlocked, zoneId);
            }

            GameManager.Instance.LoadScene(cfg.sceneName);
        }

        void RefreshZoneAccess()
        {
            foreach (var z in allZones)
            {
                bool unlocked = IsZoneUnlocked(z.zoneId);
                Debug.Log($"[ZoneManager] {z.displayName} (Lv{z.levelRequired}): {(unlocked ? "UNLOCKED" : "LOCKED")}");
            }
        }
    }
}
