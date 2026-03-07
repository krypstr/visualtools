using UnityEngine;
using Veloria.Core;

namespace Veloria.World
{
    [RequireComponent(typeof(Collider))]
    public class FastTravelPortal : MonoBehaviour, Player.IInteractable
    {
        public string portalId;
        public string displayName = "Portal";
        public ZoneConfig[] destinations;

        public void Interact(GameObject interactor)
        {
            UI.WorldMapUI.Instance?.OpenForFastTravel(destinations);
        }

        void OnTriggerEnter(Collider other)
        {
            if (other.CompareTag("Player"))
                UI.WorldMapUI.Instance?.OpenForFastTravel(destinations);
        }
    }
}
