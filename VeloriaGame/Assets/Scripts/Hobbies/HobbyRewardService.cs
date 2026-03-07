using UnityEngine;
using Veloria.Core;

namespace Veloria.Hobbies
{
    public static class HobbyRewardService
    {
        static readonly int[] HobbyLevelThresholds = { 0, 50, 150, 350, 700, 1200, 2000 };

        public static void AddXPAndHobbyLevel(ref int hobbyLevel, int xpGain)
        {
            var player = GameManager.Instance.Player;

            // Find which hobby XP pool to use
            int currentXP = GetHobbyXP(hobbyLevel, xpGain);
            currentXP += xpGain;

            while (hobbyLevel < HobbyLevelThresholds.Length - 1
                && currentXP >= HobbyLevelThresholds[hobbyLevel + 1])
            {
                hobbyLevel++;
                int velBonus = 10 + hobbyLevel * 5;
                GameManager.Instance.Currency.AddVels(velBonus, $"Hobby Level Up Bonus");
                Debug.Log($"[HobbyReward] Hobby level up! Now {hobbyLevel}");
            }

            SaveSystem.Save(player);
            EventBus.Emit(GameEvent.HobbyCompleted, xpGain);
        }

        static int GetHobbyXP(int level, int earned) => level * 10 + earned;
    }
}
