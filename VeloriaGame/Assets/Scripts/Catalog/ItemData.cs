using UnityEngine;

namespace Veloria.Catalog
{
    public enum ItemCategory
    {
        Vehicle, OutfitSet, Hat, Glasses, Necklace, Backpack, HairStyle,
        FurnitureCozy, FurnitureModern, FurnitureRustic, FurnitureRoyal, FurnitureFuturistic,
        Seed, Fish, Gem, Consumable, QuestItem
    }

    public enum GenderTarget { All, MaleOnly, FemaleOnly }

    [System.Serializable]
    public class ItemData
    {
        public string       itemId;
        public string       displayName;
        public string       description;
        public ItemCategory category;
        public GenderTarget genderTarget   = GenderTarget.All;
        public int          velPrice       = 0;
        public int          levelRequired  = 0;
        public bool         isStarterItem  = false;
        public Sprite       icon;

        // Vehicle-specific
        public Player.VehicleType vehicleType    = Player.VehicleType.None;
        public float              vehicleSpeed   = 0f;
        public string             vehicleBoostDesc = "";

        // Outfit-specific
        public Mesh     bodyMesh;
        public Mesh     legsMesh;
        public Mesh     shoesMesh;
        public Material bodyMat;
        public Material legsMat;
        public Material shoesMat;

        // Furniture-specific
        public GameObject prefab;
        public int        gridWidth  = 1;
        public int        gridHeight = 1;
    }
}
