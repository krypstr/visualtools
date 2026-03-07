using UnityEngine;
using System.Collections.Generic;
using Veloria.Core;
using Veloria.Catalog;

namespace Veloria.Vehicles
{
    public class VehicleGarage : MonoBehaviour
    {
        public static VehicleGarage Instance { get; private set; }

        void Awake()
        {
            if (Instance != null && Instance != this) { Destroy(gameObject); return; }
            Instance = this;
        }

        public List<ItemData> GetOwnedVehicles()
        {
            var owned = new List<ItemData>();
            foreach (var id in GameManager.Instance.Player.ownedVehicleIds)
            {
                var data = ItemCatalog.Get(id);
                if (data != null) owned.Add(data);
            }
            return owned;
        }

        public bool EquipVehicle(string vehicleId)
        {
            var player = GameManager.Instance.Player;
            if (!player.ownedVehicleIds.Contains(vehicleId)) return false;
            player.equippedVehicleId = vehicleId;
            SaveSystem.Save(player);
            EventBus.Emit(GameEvent.VehicleChanged, vehicleId);
            return true;
        }

        public bool PurchaseVehicle(string vehicleId)
        {
            var player = GameManager.Instance.Player;
            if (player.ownedVehicleIds.Contains(vehicleId))
            {
                Debug.Log("[Garage] Already owned.");
                return false;
            }

            var data = ItemCatalog.Get(vehicleId);
            if (data == null) return false;

            if (player.level < data.levelRequired)
            {
                Debug.Log($"[Garage] Level {data.levelRequired} required.");
                return false;
            }

            if (!GameManager.Instance.Currency.SpendVels(data.velPrice, $"Buy Vehicle: {data.displayName}"))
                return false;

            player.ownedVehicleIds.Add(vehicleId);
            SaveSystem.Save(player);
            EventBus.Emit(GameEvent.ItemPurchased, vehicleId);
            return true;
        }
    }
}
