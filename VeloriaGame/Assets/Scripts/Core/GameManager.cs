using UnityEngine;
using UnityEngine.SceneManagement;
using System.Collections;

namespace Veloria.Core
{
    /// <summary>
    /// Central game bootstrap. Persists across scenes. Initialises all singleton services.
    /// </summary>
    public class GameManager : MonoBehaviour
    {
        public static GameManager Instance { get; private set; }

        [Header("Scene Names")]
        public string mainMenuScene  = "MainMenu";
        public string starterScene   = "StarterVillage";

        // Service references (auto-initialised)
        public Currency.CurrencyService  Currency    { get; private set; }
        public Ads.AdManager             Ads         { get; private set; }
        public World.ZoneManager         ZoneManager { get; private set; }
        public Skills.SkillTreeManager   SkillTree   { get; private set; }
        public Quests.QuestManager       Quests      { get; private set; }
        public Multiplayer.SocialManager Social      { get; private set; }
        public Home.HomeManager          Home        { get; private set; }

        private PlayerData _playerData;
        public PlayerData Player => _playerData;

        void Awake()
        {
            if (Instance != null && Instance != this) { Destroy(gameObject); return; }
            Instance = this;
            DontDestroyOnLoad(gameObject);
            BootstrapServices();
        }

        void BootstrapServices()
        {
            _playerData = SaveSystem.Load();

            Currency    = GetOrAdd<Currency.CurrencyService>();
            Ads         = GetOrAdd<Ads.AdManager>();
            ZoneManager = GetOrAdd<World.ZoneManager>();
            SkillTree   = GetOrAdd<Skills.SkillTreeManager>();
            Quests      = GetOrAdd<Quests.QuestManager>();
            Social      = GetOrAdd<Multiplayer.SocialManager>();
            Home        = GetOrAdd<Home.HomeManager>();

            EventBus.Emit(GameEvent.GameReady);
            DailyLoginBonus();
        }

        T GetOrAdd<T>() where T : Component
        {
            var c = GetComponent<T>();
            return c != null ? c : gameObject.AddComponent<T>();
        }

        void DailyLoginBonus()
        {
            string today = System.DateTime.UtcNow.ToString("yyyy-MM-dd");
            if (_playerData.lastLoginDate != today)
            {
                _playerData.lastLoginDate = today;
                _playerData.consecutiveLoginDays++;
                int bonus = 5 + Mathf.Min(_playerData.consecutiveLoginDays, 10);
                Currency.AddVels(bonus, "Daily Login Bonus");
                SaveSystem.Save(_playerData);
                EventBus.Emit(GameEvent.DailyBonusAwarded, bonus);
            }
        }

        public void LoadScene(string sceneName)
        {
            StartCoroutine(LoadSceneAsync(sceneName));
        }

        IEnumerator LoadSceneAsync(string sceneName)
        {
            EventBus.Emit(GameEvent.SceneLoadStart, sceneName);
            var op = SceneManager.LoadSceneAsync(sceneName);
            while (!op.isDone) yield return null;
            EventBus.Emit(GameEvent.SceneLoadComplete, sceneName);
        }

        void OnApplicationPause(bool paused)
        {
            if (paused) SaveSystem.Save(_playerData);
        }

        void OnApplicationQuit()
        {
            SaveSystem.Save(_playerData);
        }
    }
}
