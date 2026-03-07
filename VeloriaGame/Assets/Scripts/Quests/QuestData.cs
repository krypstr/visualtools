using UnityEngine;

namespace Veloria.Quests
{
    public enum QuestType { FishCatch, Harvest, Mine, Explore, Purchase, Social, Combat, Daily }

    [CreateAssetMenu(fileName = "QuestData", menuName = "Veloria/Quest Data")]
    public class QuestData : ScriptableObject
    {
        [Header("Identity")]
        public string    questId;
        public string    title;
        [TextArea(2, 5)]
        public string    description;
        public QuestType questType;
        public Sprite    icon;

        [Header("Objective")]
        public string   targetItemId;     // e.g. fish species, zone ID, item ID
        public int      targetCount  = 1;

        [Header("Rewards")]
        public int velReward   = 15;
        public int xpReward    = 30;
        public string[] itemRewardIds;    // Optional item rewards

        [Header("Chain")]
        public string[] prerequisiteQuestIds;
        public string   nextQuestId;     // Auto-starts after completion

        [Header("Time Gate")]
        public bool isDailyQuest = false;
        public bool isRepeatable = false;
    }
}
