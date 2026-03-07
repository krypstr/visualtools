using UnityEngine;
using UnityEngine.EventSystems;
using Veloria.Core;
using Veloria.Catalog;

namespace Veloria.Home
{
    /// <summary>
    /// Handles drag-and-drop furniture placement inside the home.
    /// Attach to a placement grid GameObject in the home scene.
    /// </summary>
    public class FurniturePlacer : MonoBehaviour
    {
        public static FurniturePlacer Instance { get; private set; }

        [Header("Grid Settings")]
        public int   gridWidth    = 20;
        public int   gridHeight   = 20;
        public float cellSize     = 1f;
        public LayerMask floorLayer;

        [Header("Preview")]
        public Material validMaterial;
        public Material invalidMaterial;

        private bool        _placementMode = false;
        private string      _pendingItemId;
        private GameObject  _previewGo;
        private ItemData    _pendingData;

        void Awake()
        {
            if (Instance != null && Instance != this) { Destroy(gameObject); return; }
            Instance = this;
        }

        public void StartPlacement(string itemId)
        {
            _pendingData   = ItemCatalog.Get(itemId);
            if (_pendingData?.prefab == null) return;

            _pendingItemId = itemId;
            _placementMode = true;

            _previewGo = Instantiate(_pendingData.prefab);
            SetPreviewMaterial(true);
        }

        void Update()
        {
            if (!_placementMode || _previewGo == null) return;

            Ray ray = Camera.main.ScreenPointToRay(Input.mousePosition);
            if (Physics.Raycast(ray, out RaycastHit hit, 100f, floorLayer))
            {
                Vector3 snapped = SnapToGrid(hit.point);
                _previewGo.transform.position = snapped;
                bool valid = IsPositionValid(snapped);
                SetPreviewMaterial(valid);

                if (Input.GetMouseButtonDown(0) && valid && !EventSystem.current.IsPointerOverGameObject())
                    ConfirmPlacement(snapped);
            }

            // Rotate with R
            if (Input.GetKeyDown(KeyCode.R))
                _previewGo.transform.Rotate(0, 90f, 0);

            // Cancel with Escape
            if (Input.GetKeyDown(KeyCode.Escape))
                CancelPlacement();
        }

        void ConfirmPlacement(Vector3 pos)
        {
            float rot = _previewGo.transform.eulerAngles.y;
            HomeManager.Instance.PlaceFurniture(_pendingItemId, pos, rot, 0);
            CancelPlacement();
        }

        public void CancelPlacement()
        {
            _placementMode = false;
            if (_previewGo != null) Destroy(_previewGo);
            _previewGo = null;
        }

        Vector3 SnapToGrid(Vector3 worldPos)
        {
            float x = Mathf.Round(worldPos.x / cellSize) * cellSize;
            float z = Mathf.Round(worldPos.z / cellSize) * cellSize;
            return new Vector3(x, worldPos.y, z);
        }

        bool IsPositionValid(Vector3 pos)
        {
            // Basic overlap check
            Collider[] cols = Physics.OverlapBox(pos + Vector3.up * 0.5f, Vector3.one * 0.45f);
            foreach (var c in cols)
                if (c.gameObject != _previewGo) return false;
            return true;
        }

        void SetPreviewMaterial(bool valid)
        {
            var renderers = _previewGo.GetComponentsInChildren<Renderer>();
            foreach (var r in renderers)
                r.material = valid ? validMaterial : invalidMaterial;
        }
    }
}
