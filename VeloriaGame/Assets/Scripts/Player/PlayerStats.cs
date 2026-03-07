using UnityEngine;
using Veloria.Core;

namespace Veloria.Player
{
    public class PlayerStats : MonoBehaviour
    {
        // ── Live stats ────────────────────────────────────────────────────────
        [Header("Live Stats")]
        public float maxHealth   = 100f;
        public float health      = 100f;
        public float maxStamina  = 100f;
        public float stamina     = 100f;
        public float staminaRegen = 8f;   // per second when not sprinting

        // ── Derived from PlayerData ───────────────────────────────────────────
        public int  Level => GameManager.Instance.Player.level;
        public int  XP    => GameManager.Instance.Player.xp;
        public int  XPNeeded => PlayerData.XpForLevel(Level);
        public int  VelBalance => GameManager.Instance.Player.velBalance;

        // ── Stat bonuses from skills / items ─────────────────────────────────
        [HideInInspector] public float moveSpeedBonus  = 0f;
        [HideInInspector] public float fishingBonus    = 0f;
        [HideInInspector] public float gardenBonus     = 0f;
        [HideInInspector] public float miningBonus     = 0f;

        void Update()
        {
            if (stamina < maxStamina)
                stamina = Mathf.Min(maxStamina, stamina + staminaRegen * Time.deltaTime);
        }

        public void AddXP(int amount)
        {
            var p = GameManager.Instance.Player;
            p.xp += amount;
            bool leveledUp = false;
            while (p.TryLevelUp())
            {
                leveledUp = true;
                OnLevelUp(p.level);
            }
            if (leveledUp)
            {
                SaveSystem.Save(p);
                EventBus.Emit(GameEvent.PlayerLevelUp, p.level);
            }
        }

        void OnLevelUp(int newLevel)
        {
            maxHealth  += 5f;
            health      = maxHealth;
            maxStamina += 3f;
            stamina     = maxStamina;
            GameManager.Instance.Currency.AddVels(20, $"Level Up Bonus (Lv{newLevel})");
            Debug.Log($"[PlayerStats] Level up! Now Lv{newLevel}");
        }

        public bool UseStamina(float amount)
        {
            if (stamina < amount) return false;
            stamina -= amount;
            return true;
        }

        public void TakeDamage(float amount)
        {
            health = Mathf.Max(0, health - amount);
            if (health <= 0) EventBus.Emit(GameEvent.PlayerDied);
        }

        public void Heal(float amount)
        {
            health = Mathf.Min(maxHealth, health + amount);
        }
    }
}
