using UnityEngine;
using System.Collections.Generic;

namespace Veloria.Catalog
{
    /// <summary>
    /// MonoBehaviour that holds Inspector-assigned Unity assets (Meshes, Materials, Prefabs)
    /// for every ItemData and feeds them into the static ItemCatalog at runtime.
    /// Place on a persistent GameObject in the bootstrap scene.
    /// </summary>
    public class CatalogLoader : MonoBehaviour
    {
        [Header("Runtime Item Overrides")]
        [Tooltip("Drag ItemData ScriptableObjects here to supply meshes/materials/prefabs.")]
        public List<ItemDataAsset> itemAssets = new List<ItemDataAsset>();

        void Awake()
        {
            var converted = new List<ItemData>();
            foreach (var asset in itemAssets)
                converted.Add(asset.ToItemData());

            ItemCatalog.Initialize(converted);
        }
    }

    [System.Serializable]
    public class ItemDataAsset
    {
        public string    itemId;
        public Mesh      bodyMesh;
        public Mesh      legsMesh;
        public Mesh      shoesMesh;
        public Material  bodyMat;
        public Material  legsMat;
        public Material  shoesMat;
        public GameObject prefab;
        public Sprite    icon;

        public ItemData ToItemData()
        {
            // Base data comes from the static definitions — we just layer in Unity assets
            var d = ItemCatalog.Get(itemId) ?? new ItemData { itemId = itemId };
            d.bodyMesh  = bodyMesh;
            d.legsMesh  = legsMesh;
            d.shoesMesh = shoesMesh;
            d.bodyMat   = bodyMat;
            d.legsMat   = legsMat;
            d.shoesMat  = shoesMat;
            d.prefab    = prefab;
            d.icon      = icon;
            return d;
        }
    }
}
