using UnityEngine;
using UnityEngine.InputSystem;
using Veloria.Core;

namespace Veloria.Player
{
    [RequireComponent(typeof(CharacterController))]
    [RequireComponent(typeof(PlayerStats))]
    public class PlayerController : MonoBehaviour
    {
        [Header("Movement")]
        public float walkSpeed    = 4f;
        public float runSpeed     = 8f;
        public float jumpHeight   = 1.5f;
        public float gravity      = -20f;
        public float turnSmoothTime = 0.1f;

        [Header("Camera")]
        public Transform cameraTransform;

        private CharacterController _cc;
        private PlayerStats         _stats;
        private Vector3             _velocity;
        private float               _turnSmoothVelocity;
        private bool                _isInVehicle;
        private bool                _isDead;

        // Input (new Input System)
        private PlayerInput  _input;
        private Vector2      _moveInput;
        private bool         _sprintHeld;
        private bool         _jumpPressed;

        void Awake()
        {
            _cc    = GetComponent<CharacterController>();
            _stats = GetComponent<PlayerStats>();
            _input = GetComponent<PlayerInput>();

            EventBus.Subscribe(GameEvent.PlayerDied,      _ => OnDeath());
            EventBus.Subscribe(GameEvent.PlayerRespawned, _ => OnRespawn());
        }

        void OnDestroy()
        {
            EventBus.Unsubscribe(GameEvent.PlayerDied,      _ => OnDeath());
            EventBus.Unsubscribe(GameEvent.PlayerRespawned, _ => OnRespawn());
        }

        // ── Input callbacks (hooked via PlayerInput component) ────────────────
        public void OnMove(InputValue value)   => _moveInput  = value.Get<Vector2>();
        public void OnSprint(InputValue value) => _sprintHeld = value.isPressed;
        public void OnJump(InputValue value)   { if (value.isPressed) _jumpPressed = true; }
        public void OnInteract(InputValue value) { if (value.isPressed) TryInteract(); }

        void Update()
        {
            if (_isDead || _isInVehicle) return;
            HandleMovement();
            SavePositionThrottled();
        }

        void HandleMovement()
        {
            bool grounded = _cc.isGrounded;
            if (grounded && _velocity.y < 0) _velocity.y = -2f;

            // Jump
            if (_jumpPressed && grounded)
            {
                _velocity.y = Mathf.Sqrt(jumpHeight * -2f * gravity);
                _stats.UseStamina(8f);
            }
            _jumpPressed = false;

            // Stamina-gated sprint
            float targetSpeed = ((_sprintHeld && _stats.UseStamina(12f * Time.deltaTime))
                ? runSpeed : walkSpeed) + _stats.moveSpeedBonus;

            if (_moveInput.magnitude >= 0.1f)
            {
                float targetAngle = Mathf.Atan2(_moveInput.x, _moveInput.y) * Mathf.Rad2Deg
                                  + (cameraTransform != null ? cameraTransform.eulerAngles.y : 0f);
                float angle = Mathf.SmoothDampAngle(transform.eulerAngles.y, targetAngle,
                                                    ref _turnSmoothVelocity, turnSmoothTime);
                transform.rotation = Quaternion.Euler(0f, angle, 0f);

                Vector3 moveDir = Quaternion.Euler(0f, targetAngle, 0f) * Vector3.forward;
                _cc.Move(moveDir.normalized * targetSpeed * Time.deltaTime);
            }

            _velocity.y += gravity * Time.deltaTime;
            _cc.Move(_velocity * Time.deltaTime);
        }

        void TryInteract()
        {
            Collider[] hits = Physics.OverlapSphere(transform.position, 2f);
            foreach (var hit in hits)
            {
                var interactable = hit.GetComponent<IInteractable>();
                if (interactable != null) { interactable.Interact(gameObject); break; }
            }
        }

        public void EnterVehicle()  => _isInVehicle = true;
        public void ExitVehicle()   => _isInVehicle = false;

        // Save position every 5 seconds
        private float _saveTimer;
        void SavePositionThrottled()
        {
            _saveTimer += Time.deltaTime;
            if (_saveTimer < 5f) return;
            _saveTimer = 0f;
            var p = GameManager.Instance.Player;
            p.lastPosition = Vector3Serializable.From(transform.position);
            SaveSystem.Save(p);
        }

        void OnDeath()
        {
            _isDead = true;
            Debug.Log("[PlayerController] Player died.");
        }

        void OnRespawn()
        {
            _isDead = false;
            _stats.health = _stats.maxHealth * 0.5f;
        }
    }

    public interface IInteractable
    {
        void Interact(GameObject interactor);
    }
}
