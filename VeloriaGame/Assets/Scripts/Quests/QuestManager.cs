using UnityEngine;
using System.Collections.Generic;
using System.Linq;
using Veloria.Core;

namespace Veloria.Quests
{
    public class QuestManager : MonoBehaviour
    {
        public static QuestManager Instance { get; private set; }

        [Header("All Quests")]
        public QuestData[] allQuests;

        private Dictionary<string, int> _questProgress = new Dictionary<string, int>();

        void Awake()
        {
            if (Instance != null && Instance != this) { Destroy(gameObject); return; }
            Instance = this;
        }

        void Start()
        {
            SubscribeToEvents();
        }

        void SubscribeToEvents()
        {
            EventBus.Subscribe(GameEvent.FishCaught,   data => TrackProgress(QuestType.FishCatch, 1));
            EventBus.Subscribe(GameEvent.HarvestReady, data => TrackProgress(QuestType.Harvest, 1));
            EventBus.Subscribe(GameEvent.GemMined,     data => TrackProgress(QuestType.Mine, 1));
            EventBus.Subscribe(GameEvent.ZoneUnlocked, data => TrackProgress(QuestType.Explore, 1));
            EventBus.Subscribe(GameEvent.ItemPurchased,data => TrackProgress(QuestType.Purchase, 1));
        }

        void OnDestroy()
        {
            EventBus.Unsubscribe(GameEvent.FishCaught,   _ => { });
            EventBus.Unsubscribe(GameEvent.HarvestReady, _ => { });
        }

        void TrackProgress(QuestType type, int amount)
        {
            var player   = GameManager.Instance.Player;
            var actives  = GetActiveQuestData().Where(q => q.questType == type);

            foreach (var quest in actives)
            {
                if (!_questProgress.ContainsKey(quest.questId))
                    _questProgress[quest.questId] = 0;

                _questProgress[quest.questId] += amount;

                if (_questProgress[quest.questId] >= quest.targetCount)
                    CompleteQuest(quest.questId);
            }
        }

        public void CompleteQuest(string questId)
        {
            var player = GameManager.Instance.Player;
            if (player.completedQuestIds.Contains(questId)) return;

            var quest = GetQuestData(questId);
            if (quest == null) return;

            player.completedQuestIds.Add(questId);
            player.activeQuestIds.Remove(questId);

            GameManager.Instance.Currency.AddVels(quest.velReward, $"Quest: {quest.title}");
            FindObjectOfType<Player.PlayerStats>()?.AddXP(quest.xpReward);
            SaveSystem.Save(player);
            EventBus.Emit(GameEvent.QuestCompleted, questId);

            // Chain next quest
            if (!string.IsNullOrEmpty(quest.nextQuestId))
                StartQuest(quest.nextQuestId);
        }

        public bool StartQuest(string questId)
        {
            var player = GameManager.Instance.Player;
            if (player.activeQuestIds.Contains(questId) || player.completedQuestIds.Contains(questId))
                return false;

            var quest = GetQuestData(questId);
            if (quest == null) return false;

            // Check prerequisites
            foreach (var prereq in quest.prerequisiteQuestIds)
                if (!player.completedQuestIds.Contains(prereq)) return false;

            player.activeQuestIds.Add(questId);
            SaveSystem.Save(player);
            EventBus.Emit(GameEvent.QuestStarted, questId);
            return true;
        }

        public QuestData GetQuestData(string id)
            => allQuests.FirstOrDefault(q => q.questId == id);

        public List<QuestData> GetActiveQuestData()
        {
            var ids = GameManager.Instance.Player.activeQuestIds;
            return allQuests.Where(q => ids.Contains(q.questId)).ToList();
        }

        public int GetProgress(string questId)
        {
            _questProgress.TryGetValue(questId, out int v);
            return v;
        }
    }
}
