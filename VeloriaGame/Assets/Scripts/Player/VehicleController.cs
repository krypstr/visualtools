using UnityEngine;
using UnityEngine.InputSystem;
using Veloria.Core;

namespace Veloria.Player
{
    public enum VehicleType { None, Bicycle, Skateboard, Scooter, BMX,
                              QuadBike, SportsCar, MuscleCar, SuperCar, OffRoadTruck,
                              Rowboat, JetSki, Sailboat, Speedboat, Yacht,
                              HangGlider, Paraglider, HotAirBalloon, Gyroplane, PrivateJet }

    public class VehicleController : MonoBehaviour
    {
        [Header("Vehicle Settings")]
        public VehicleType vehicleType    = VehicleType.None;
        public float       baseSpeed      = 10f;
        public float       boostSpeed     = 20f;
        public float       turnSpeed      = 80f;
        public bool        isWaterVehicle = false;
        public bool        isAirVehicle   = false;
        public float       liftForce      = 5f;      // For gliders / air vehicles

        [Header("FX")]
        public ParticleSystem engineParticle;
        public AudioSource    engineAudio;
        public AudioClip      engineSfx;

        private Rigidbody _rb;
        private bool      _boosting;
        private Vector2   _moveInput;
        private Transform _playerSeat;
        private GameObject _mountedPlayer;
        private PlayerController _playerCtrl;

        void Awake()
        {
            _rb = GetComponent<Rigidbody>();
        }

        public void OnMove(InputValue v)   => _moveInput = v.Get<Vector2>();
        public void OnBoost(InputValue v)  => _boosting  = v.isPressed;

        public void MountPlayer(GameObject player, Transform seatTransform)
        {
            _mountedPlayer = player;
            _playerSeat    = seatTransform;
            _playerCtrl    = player.GetComponent<PlayerController>();
            _playerCtrl?.EnterVehicle();

            player.transform.SetParent(seatTransform);
            player.transform.localPosition = Vector3.zero;
            player.transform.localRotation = Quaternion.identity;

            if (engineAudio && engineSfx)
            { engineAudio.clip = engineSfx; engineAudio.loop = true; engineAudio.Play(); }

            engineParticle?.Play();
        }

        public void DismountPlayer()
        {
            if (_mountedPlayer == null) return;
            _mountedPlayer.transform.SetParent(null);
            _playerCtrl?.ExitVehicle();
            _mountedPlayer = null;

            engineAudio?.Stop();
            engineParticle?.Stop();
        }

        void FixedUpdate()
        {
            if (_mountedPlayer == null) return;

            float speed = _boosting ? boostSpeed : baseSpeed;

            if (isAirVehicle)
            {
                Vector3 forward = transform.forward * _moveInput.y * speed;
                Vector3 strafe  = transform.right   * _moveInput.x * speed * 0.5f;
                Vector3 lift    = Vector3.up * liftForce;
                _rb.linearVelocity = Vector3.Lerp(_rb.linearVelocity, forward + strafe + lift, 0.1f);
            }
            else if (isWaterVehicle)
            {
                Vector3 move = transform.forward * _moveInput.y * speed;
                _rb.linearVelocity = new Vector3(move.x, 0f, move.z);
            }
            else
            {
                _rb.linearVelocity = transform.forward * _moveInput.y * speed;
            }

            if (_moveInput.x != 0)
                _rb.angularVelocity = Vector3.up * _moveInput.x * turnSpeed * Mathf.Deg2Rad;
        }
    }
}
