using UnityEngine;
using System.Collections;
using Veloria.Core;

namespace Veloria.Hobbies
{
    /// <summary>
    /// Fishing mini-game.
    /// 1. Player casts line (hold to aim, release to cast).
    /// 2. Fish nibble indicator appears — player must press at right moment.
    /// 3. Reel timing bar — keep cursor in green zone while reeling.
    /// </summary>
    public class FishingMinigame : MonoBehaviour
    {
        public static FishingMinigame Instance { get; private set; }

        [Header("Fish Rarities (cumulative chance)")]
        public FishSpecies[] fishTable;

        [Header("Timing Settings")]
        public float castHoldMax     = 3f;
        public float nibbleWaitMin   = 2f;
        public float nibbleWaitMax   = 8f;
        public float reelWindowWidth = 0.25f;   // Fraction of bar that is "green"

        private bool   _active;
        private bool   _casting;
        private float  _castPower;
        private bool   _waitingForNibble;
        private bool   _reeling;
        private float  _reelIndicator;   // 0–1
        private float  _reelGreenPos;
        private FishSpecies _pendingFish;

        // UI callback
        public System.Action<FishingState, float> onStateChange;

        void Awake()
        {
            if (Instance != null && Instance != this) { Destroy(gameObject); return; }
            Instance = this;
        }

        public void StartFishing()
        {
            if (_active) return;
            _active  = true;
            _casting = false;
            onStateChange?.Invoke(FishingState.Ready, 0f);
        }

        public void StopFishing()
        {
            _active = _casting = _waitingForNibble = _reeling = false;
            StopAllCoroutines();
            onStateChange?.Invoke(FishingState.Idle, 0f);
        }

        void Update()
        {
            if (!_active) return;

            // ── CAST ──────────────────────────────────────────────────────────
            if (!_casting && !_waitingForNibble && !_reeling)
            {
                if (Input.GetButtonDown("Fire1"))
                {
                    _casting   = true;
                    _castPower = 0f;
                }
            }

            if (_casting)
            {
                _castPower = Mathf.Min(_castPower + Time.deltaTime / castHoldMax, 1f);
                onStateChange?.Invoke(FishingState.Casting, _castPower);

                if (Input.GetButtonUp("Fire1"))
                {
                    _casting = false;
                    StartCoroutine(WaitForNibble());
                }
            }

            // ── REEL ─────────────────────────────────────────────────────────
            if (_reeling)
            {
                // Indicator bounces between 0 and 1
                _reelIndicator = (Mathf.Sin(Time.time * 3f) + 1f) / 2f;
                onStateChange?.Invoke(FishingState.Reeling, _reelIndicator);

                if (Input.GetButtonDown("Fire1"))
                {
                    float diff = Mathf.Abs(_reelIndicator - _reelGreenPos);
                    if (diff < reelWindowWidth / 2f)
                        CatchFish();
                    else
                        FishEscaped();
                }
            }
        }

        IEnumerator WaitForNibble()
        {
            _waitingForNibble = true;
            onStateChange?.Invoke(FishingState.Waiting, 0f);
            yield return new WaitForSeconds(Random.Range(nibbleWaitMin, nibbleWaitMax));

            _pendingFish      = RollFish();
            _reelGreenPos     = Random.Range(0.2f, 0.8f);
            _waitingForNibble = false;
            _reeling          = true;
            onStateChange?.Invoke(FishingState.Nibble, _reelGreenPos);
        }

        void CatchFish()
        {
            _reeling = false;
            int vels = _pendingFish.velValue;
            int xp   = _pendingFish.xpValue;

            var catchData = new FishCatchSave {
                species    = _pendingFish.speciesName,
                sizeMeters = Random.Range(_pendingFish.sizeMin, _pendingFish.sizeMax),
                velValue   = vels,
                caughtAt   = System.DateTime.UtcNow.ToString("o"),
                zone       = GameManager.Instance.Player.currentZone
            };

            var player = GameManager.Instance.Player;
            player.fishCatches.Add(catchData);
            SaveSystem.Save(player);

            GameManager.Instance.Currency.AddVels(vels, $"Caught {_pendingFish.speciesName}");
            HobbyRewardService.AddXPAndHobbyLevel(ref player.fishingLevel, xp);
            EventBus.Emit(GameEvent.FishCaught, catchData);
            onStateChange?.Invoke(FishingState.Caught, vels);

            // Ready for next cast
            Invoke(nameof(ResetToReady), 1.5f);
        }

        void FishEscaped()
        {
            _reeling = false;
            onStateChange?.Invoke(FishingState.Escaped, 0f);
            Invoke(nameof(ResetToReady), 1.5f);
        }

        void ResetToReady() => onStateChange?.Invoke(FishingState.Ready, 0f);

        FishSpecies RollFish()
        {
            float roll = Random.value;
            foreach (var f in fishTable)
                if (roll <= f.cumulativeChance) return f;
            return fishTable[fishTable.Length - 1];
        }
    }

    public enum FishingState { Idle, Ready, Casting, Waiting, Nibble, Reeling, Caught, Escaped }

    [System.Serializable]
    public class FishSpecies
    {
        public string speciesName;
        public float  cumulativeChance;   // 0–1 cumulative
        public float  sizeMin;
        public float  sizeMax;
        public int    velValue;
        public int    xpValue;
        public bool   isRare;
    }
}
