using UnityEngine;
using Veloria.Core;

namespace Veloria.Currency
{
    public class CurrencyService : MonoBehaviour
    {
        public int Balance => GameManager.Instance.Player.velBalance;

        public bool AddVels(int amount, string reason = "")
        {
            if (amount <= 0) return false;
            var p = GameManager.Instance.Player;
            p.velBalance       += amount;
            p.totalVelsEarned  += amount;

            var log = new AdRewardLogEntry { velsEarned = amount, adType = reason,
                                             timestamp  = System.DateTime.UtcNow.ToString("o") };
            p.adLog.Add(log);

            SaveSystem.Save(p);
            EventBus.Emit(GameEvent.VelsAdded, amount);
            Debug.Log($"[Currency] +{amount} Vels ({reason}). Balance: {p.velBalance}");
            return true;
        }

        public bool SpendVels(int amount, string reason = "")
        {
            var p = GameManager.Instance.Player;
            if (p.velBalance < amount)
            {
                EventBus.Emit(GameEvent.VelsInsufficient, amount);
                Debug.LogWarning($"[Currency] Not enough Vels (need {amount}, have {p.velBalance}).");
                return false;
            }
            p.velBalance      -= amount;
            p.totalVelsSpent  += amount;
            SaveSystem.Save(p);
            EventBus.Emit(GameEvent.VelsSpent, amount);
            Debug.Log($"[Currency] -{amount} Vels ({reason}). Balance: {p.velBalance}");
            return true;
        }

        public bool CanAfford(int amount) => Balance >= amount;
    }
}
