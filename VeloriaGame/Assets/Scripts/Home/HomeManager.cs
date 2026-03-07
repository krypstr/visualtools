using UnityEngine;
using System.Collections.Generic;
using Veloria.Core;
using Veloria.Catalog;

namespace Veloria.Home
{
    public class HomeManager : MonoBehaviour
    {
        public static HomeManager Instance { get; private set; }

        [Header("Room Root Transforms (assign in Inspector)")]
        public Transform[] roomRoots;       // One per room level (1-4)

        private List<GameObject> _spawnedFurniture = new List<GameObject>();

        void Awake()
        {
            if (Instance != null && Instance != this) { Destroy(gameObject); return; }
            Instance = this;
        }

        public void LoadHome()
        {
            ClearSpawnedFurniture();
            var saves = GameManager.Instance.Player.homeFurniture;
            foreach (var save in saves)
                SpawnFurniture(save);
        }

        void SpawnFurniture(PlacedFurniture save)
        {
            var data = ItemCatalog.Get(save.itemId);
            if (data?.prefab == null) return;

            Transform parent = save.roomIndex < roomRoots.Length ? roomRoots[save.roomIndex] : transform;
            var go = Instantiate(data.prefab, save.position.ToVector3(),
                                 Quaternion.Euler(0, save.rotation, 0), parent);
            go.name = save.itemId;
            _spawnedFurniture.Add(go);
        }

        public bool PlaceFurniture(string itemId, Vector3 worldPos, float rotation, int roomIndex)
        {
            var player = GameManager.Instance.Player;

            if (!player.ownedItemIds.Contains(itemId))
            {
                Debug.LogWarning($"[HomeManager] Player doesn't own {itemId}.");
                return false;
            }

            var save = new PlacedFurniture {
                itemId    = itemId,
                position  = Vector3Serializable.From(worldPos),
                rotation  = rotation,
                roomIndex = roomIndex
            };

            player.homeFurniture.Add(save);
            SaveSystem.Save(player);
            SpawnFurniture(save);
            EventBus.Emit(GameEvent.FurniturePlaced, itemId);
            return true;
        }

        public void RemoveFurniture(string itemId, int index)
        {
            var player = GameManager.Instance.Player;
            if (index < 0 || index >= player.homeFurniture.Count) return;
            player.homeFurniture.RemoveAt(index);
            SaveSystem.Save(player);
            LoadHome();
            EventBus.Emit(GameEvent.FurnitureMoved, itemId);
        }

        public void ExpandHome()
        {
            var player = GameManager.Instance.Player;
            if (player.homeRoomLevel >= 4) { Debug.Log("[HomeManager] Already max size!"); return; }

            int[] costs = { 0, 100, 200, 400 };
            int cost = costs[player.homeRoomLevel];

            if (!GameManager.Instance.Currency.SpendVels(cost, "Home Expansion")) return;

            player.homeRoomLevel++;
            SaveSystem.Save(player);
            EventBus.Emit(GameEvent.HomeExpanded, player.homeRoomLevel);
            Debug.Log($"[HomeManager] Home expanded to level {player.homeRoomLevel}!");
        }

        void ClearSpawnedFurniture()
        {
            foreach (var go in _spawnedFurniture)
                if (go != null) Destroy(go);
            _spawnedFurniture.Clear();
        }
    }
}
