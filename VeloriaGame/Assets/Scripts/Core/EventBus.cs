using System;
using System.Collections.Generic;
using UnityEngine;

namespace Veloria.Core
{
    public enum GameEvent
    {
        GameReady,
        DailyBonusAwarded,
        SceneLoadStart,
        SceneLoadComplete,
        VelsAdded,
        VelsSpent,
        VelsInsufficient,
        AdRewardEarned,
        PlayerLevelUp,
        ZoneUnlocked,
        ZoneLocked,
        QuestCompleted,
        QuestStarted,
        HobbyCompleted,
        FishCaught,
        HarvestReady,
        GemMined,
        ItemPurchased,
        OutfitChanged,
        VehicleChanged,
        FurniturePlaced,
        FurnitureMoved,
        HomeExpanded,
        SkillUnlocked,
        FriendVisiting,
        PlayerDied,
        PlayerRespawned,
    }

    public static class EventBus
    {
        private static readonly Dictionary<GameEvent, List<Action<object>>> _listeners
            = new Dictionary<GameEvent, List<Action<object>>>();

        public static void Subscribe(GameEvent ev, Action<object> callback)
        {
            if (!_listeners.ContainsKey(ev))
                _listeners[ev] = new List<Action<object>>();
            _listeners[ev].Add(callback);
        }

        public static void Unsubscribe(GameEvent ev, Action<object> callback)
        {
            if (_listeners.ContainsKey(ev))
                _listeners[ev].Remove(callback);
        }

        public static void Emit(GameEvent ev, object data = null)
        {
            if (!_listeners.ContainsKey(ev)) return;
            foreach (var cb in _listeners[ev].ToArray())
            {
                try { cb?.Invoke(data); }
                catch (Exception e) { Debug.LogError($"[EventBus] {ev}: {e.Message}"); }
            }
        }
    }
}
