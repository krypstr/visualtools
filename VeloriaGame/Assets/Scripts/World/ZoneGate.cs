using UnityEngine;
using Veloria.Core;
using Veloria.UI;

namespace Veloria.World
{
    /// <summary>
    /// Placed at zone boundaries. Blocks player entry if level is too low.
    /// Shows ZoneLockUI popup with level requirement.
    /// </summary>
    [RequireComponent(typeof(Collider))]
    public class ZoneGate : MonoBehaviour, Player.IInteractable
    {
        [Header("Gate Config")]
        public string targetZoneId;
        public ZoneConfig targetZoneConfig;

        [Header("Visual Feedback")]
        public GameObject lockedVFX;
        public GameObject unlockedVFX;
        public Light      gateLight;
        public Color      lockedColor   = Color.red;
        public Color      unlockedColor = new Color(0.2f, 1f, 0.4f);

        private bool _isUnlocked;

        void Start()
        {
            Refresh();
            EventBus.Subscribe(GameEvent.PlayerLevelUp, _ => Refresh());
        }

        void OnDestroy()
        {
            EventBus.Unsubscribe(GameEvent.PlayerLevelUp, _ => Refresh());
        }

        void Refresh()
        {
            _isUnlocked = GameManager.Instance.ZoneManager.IsZoneUnlocked(targetZoneId);
            if (lockedVFX   != null) lockedVFX.SetActive(!_isUnlocked);
            if (unlockedVFX != null) unlockedVFX.SetActive(_isUnlocked);
            if (gateLight   != null) gateLight.color = _isUnlocked ? unlockedColor : lockedColor;
        }

        void OnTriggerEnter(Collider other)
        {
            if (!other.CompareTag("Player")) return;

            if (_isUnlocked)
            {
                GameManager.Instance.ZoneManager.TravelToZone(targetZoneId);
            }
            else
            {
                int required = targetZoneConfig != null ? targetZoneConfig.levelRequired : 0;
                ZoneLockUI.Instance?.Show(targetZoneConfig?.displayName ?? targetZoneId, required);
            }
        }

        public void Interact(GameObject interactor)
        {
            if (_isUnlocked)
                GameManager.Instance.ZoneManager.TravelToZone(targetZoneId);
            else
            {
                int required = targetZoneConfig != null ? targetZoneConfig.levelRequired : 0;
                ZoneLockUI.Instance?.Show(targetZoneConfig?.displayName ?? targetZoneId, required);
            }
        }
    }
}
