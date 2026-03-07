using UnityEngine;
using System.Collections.Generic;
using Veloria.Core;

namespace Veloria.Player
{
    /// <summary>
    /// Swaps SkinnedMeshRenderers to apply outfits, hairstyles, accessories.
    /// Renderer slots are assigned in the Inspector.
    /// </summary>
    public class AvatarCustomizer : MonoBehaviour
    {
        [Header("Renderer Slots")]
        public SkinnedMeshRenderer hairRenderer;
        public SkinnedMeshRenderer bodyRenderer;
        public SkinnedMeshRenderer legsRenderer;
        public SkinnedMeshRenderer shoesRenderer;
        public SkinnedMeshRenderer hatRenderer;
        public SkinnedMeshRenderer glassesRenderer;
        public SkinnedMeshRenderer necklaceRenderer;
        public SkinnedMeshRenderer backpackRenderer;

        [Header("Skin Tone Materials")]
        public Material[] skinToneMaterials;   // 10 options

        [Header("Hair Meshes")]
        public Mesh[]   hairStyleMeshes;       // 16+ options (per gender)
        public Material[] hairColorMaterials;  // 12 color options

        [Header("Eye Materials")]
        public Material[] eyeColorMaterials;   // 10 options

        void Start()
        {
            ApplyFromSave();
            EventBus.Subscribe(GameEvent.OutfitChanged, _ => ApplyFromSave());
        }

        void OnDestroy()
        {
            EventBus.Unsubscribe(GameEvent.OutfitChanged, _ => ApplyFromSave());
        }

        public void ApplyFromSave()
        {
            var cfg = GameManager.Instance.Player.avatar;
            ApplySkinTone(cfg.skinToneIndex);
            ApplyHairStyle(cfg.hairStyleIndex);
            ApplyHairColor(cfg.hairColorIndex);

            string outfitId = GameManager.Instance.Player.equippedOutfitId;
            if (!string.IsNullOrEmpty(outfitId))
                ApplyOutfit(outfitId);
        }

        public void ApplySkinTone(int index)
        {
            if (skinToneMaterials == null || index >= skinToneMaterials.Length) return;
            bodyRenderer.material = skinToneMaterials[index];
        }

        public void ApplyHairStyle(int index)
        {
            if (hairStyleMeshes == null || index >= hairStyleMeshes.Length) return;
            hairRenderer.sharedMesh = hairStyleMeshes[index];
        }

        public void ApplyHairColor(int index)
        {
            if (hairColorMaterials == null || index >= hairColorMaterials.Length) return;
            hairRenderer.material = hairColorMaterials[index];
        }

        public void ApplyOutfit(string outfitId)
        {
            var catalog = Catalog.ItemCatalog.GetOutfit(outfitId);
            if (catalog == null) return;

            if (catalog.bodyMesh  != null) bodyRenderer.sharedMesh  = catalog.bodyMesh;
            if (catalog.legsMesh  != null) legsRenderer.sharedMesh  = catalog.legsMesh;
            if (catalog.shoesMesh != null) shoesRenderer.sharedMesh = catalog.shoesMesh;
            if (catalog.bodyMat   != null) bodyRenderer.material     = catalog.bodyMat;
            if (catalog.legsMat   != null) legsRenderer.material     = catalog.legsMat;
            if (catalog.shoesMat  != null) shoesRenderer.material    = catalog.shoesMat;
        }

        public void SaveAvatarConfig()
        {
            SaveSystem.Save(GameManager.Instance.Player);
        }
    }
}
