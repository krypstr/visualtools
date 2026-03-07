using UnityEngine;
using Veloria.Core;

namespace Veloria.Hobbies
{
    [RequireComponent(typeof(Collider))]
    public class MiningRock : MonoBehaviour, Player.IInteractable
    {
        [Header("Rock Settings")]
        public int    hitsRequired   = 3;
        public string[] dropTable;           // gem item IDs, weighted
        public int[]    dropWeights;
        public int      velMin = 3;
        public int      velMax = 15;
        public int      xpPerHit = 5;

        [Header("FX")]
        public ParticleSystem sparkParticle;
        public AudioClip      hitSfx;
        public AudioClip      breakSfx;
        public float          respawnSeconds = 60f;

        private int     _hitsLeft;
        private bool    _broken;
        private MeshRenderer _renderer;

        void Start()
        {
            _hitsLeft  = hitsRequired;
            _renderer  = GetComponent<MeshRenderer>();
        }

        public void Interact(GameObject interactor)
        {
            if (_broken) return;
            Hit();
        }

        void Hit()
        {
            sparkParticle?.Play();
            if (hitSfx) AudioSource.PlayClipAtPoint(hitSfx, transform.position);

            var player = GameManager.Instance.Player;
            HobbyRewardService.AddXPAndHobbyLevel(ref player.miningLevel, xpPerHit);

            _hitsLeft--;
            if (_hitsLeft <= 0)
                Break();
        }

        void Break()
        {
            _broken = true;
            if (_renderer != null) _renderer.enabled = false;
            GetComponent<Collider>().enabled = false;
            if (breakSfx) AudioSource.PlayClipAtPoint(breakSfx, transform.position);

            DropGems();
            Invoke(nameof(Respawn), respawnSeconds);
        }

        void DropGems()
        {
            string gemId = RollDrop();
            int    vels  = Random.Range(velMin, velMax + 1);
            GameManager.Instance.Currency.AddVels(vels, $"Mined {gemId}");
            EventBus.Emit(GameEvent.GemMined, gemId);
        }

        string RollDrop()
        {
            if (dropTable == null || dropTable.Length == 0) return "gem_common";
            int total = 0;
            foreach (int w in dropWeights) total += w;
            int roll = Random.Range(0, total);
            int acc  = 0;
            for (int i = 0; i < dropTable.Length; i++)
            {
                acc += dropWeights[i];
                if (roll < acc) return dropTable[i];
            }
            return dropTable[0];
        }

        void Respawn()
        {
            _hitsLeft = hitsRequired;
            _broken   = false;
            if (_renderer != null) _renderer.enabled = true;
            GetComponent<Collider>().enabled = true;
        }
    }
}
