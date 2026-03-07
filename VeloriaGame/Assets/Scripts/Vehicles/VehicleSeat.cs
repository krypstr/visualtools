using UnityEngine;
using Veloria.Core;
using Veloria.Player;

namespace Veloria.Vehicles
{
    /// <summary>
    /// Interactable component that allows the player to mount/dismount a vehicle.
    /// </summary>
    [RequireComponent(typeof(Collider))]
    public class VehicleSeat : MonoBehaviour, IInteractable
    {
        public Transform        seatPoint;
        public VehicleController vehicleController;
        public KeyCode          dismountKey = KeyCode.F;

        [Header("Prompt")]
        public string mountPrompt   = "Press F to enter vehicle";
        public string dismountPrompt= "Press F to exit vehicle";

        private bool          _occupied   = false;
        private GameObject    _rider;

        void Update()
        {
            if (_occupied && Input.GetKeyDown(dismountKey))
                Dismount();
        }

        public void Interact(GameObject interactor)
        {
            if (_occupied) return;

            string vehicleId = vehicleController != null
                ? vehicleController.vehicleType.ToString().ToLower()
                : "";

            var player = GameManager.Instance.Player;
            if (!string.IsNullOrEmpty(vehicleId) && !player.ownedVehicleIds.Contains("vehicle_" + vehicleId))
            {
                Debug.Log("[VehicleSeat] Player doesn't own this vehicle.");
                return;
            }

            Mount(interactor);
        }

        void Mount(GameObject go)
        {
            _occupied = true;
            _rider    = go;

            var cc = go.GetComponent<CharacterController>();
            if (cc != null) cc.enabled = false;

            vehicleController?.MountPlayer(go, seatPoint != null ? seatPoint : transform);
            Debug.Log("[VehicleSeat] Mounted.");
        }

        void Dismount()
        {
            vehicleController?.DismountPlayer();

            if (_rider != null)
            {
                // Move rider slightly off to avoid overlap
                _rider.transform.position = transform.position + transform.right * 1.5f;
                var cc = _rider.GetComponent<CharacterController>();
                if (cc != null) cc.enabled = true;
            }

            _occupied = false;
            _rider    = null;
            Debug.Log("[VehicleSeat] Dismounted.");
        }
    }
}
