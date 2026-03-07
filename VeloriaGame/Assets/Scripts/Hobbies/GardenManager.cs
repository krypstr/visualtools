using UnityEngine;
using System;
using System.Collections.Generic;
using Veloria.Core;

namespace Veloria.Hobbies
{
    public class GardenManager : MonoBehaviour
    {
        public static GardenManager Instance { get; private set; }

        [Header("Plot Settings")]
        public int maxPlots = 9;   // grows with gardeningLevel skill

        void Awake()
        {
            if (Instance != null && Instance != this) { Destroy(gameObject); return; }
            Instance = this;
        }

        void Start()
        {
            var player = GameManager.Instance.Player;
            // Ensure all plots exist
            while (player.gardenPlots.Count < maxPlots)
                player.gardenPlots.Add(new GardenPlotSave { plotIndex = player.gardenPlots.Count, state = "empty" });
        }

        public bool PlantSeed(int plotIndex, string seedItemId)
        {
            var plots = GameManager.Instance.Player.gardenPlots;
            if (plotIndex >= plots.Count || plots[plotIndex].state != "empty") return false;

            plots[plotIndex].state      = "planted";
            plots[plotIndex].seedItemId = seedItemId;
            plots[plotIndex].plantedAt  = DateTime.UtcNow.ToString("o");
            SaveSystem.Save(GameManager.Instance.Player);
            return true;
        }

        public bool WaterPlot(int plotIndex)
        {
            var plots = GameManager.Instance.Player.gardenPlots;
            if (plotIndex >= plots.Count || plots[plotIndex].state != "planted") return false;

            plots[plotIndex].state  = "growing";
            SaveSystem.Save(GameManager.Instance.Player);
            return true;
        }

        public void CheckGrowth()
        {
            var plots = GameManager.Instance.Player.gardenPlots;
            foreach (var plot in plots)
            {
                if (plot.state != "growing") continue;
                if (!DateTime.TryParse(plot.plantedAt, out DateTime planted)) continue;

                float growMinutes = GetGrowthTime(plot.seedItemId);
                if ((DateTime.UtcNow - planted).TotalMinutes >= growMinutes)
                    plot.state = "ready";
            }
            SaveSystem.Save(GameManager.Instance.Player);
        }

        public void Harvest(int plotIndex)
        {
            var player = GameManager.Instance.Player;
            var plots  = player.gardenPlots;
            if (plotIndex >= plots.Count || plots[plotIndex].state != "ready") return;

            var seed   = plots[plotIndex].seedItemId;
            int vels   = GetHarvestVels(seed);
            int xp     = GetHarvestXP(seed);

            plots[plotIndex].state      = "empty";
            plots[plotIndex].seedItemId = "";
            plots[plotIndex].plantedAt  = "";

            GameManager.Instance.Currency.AddVels(vels, $"Harvested {seed}");
            HobbyRewardService.AddXPAndHobbyLevel(ref player.gardeningLevel, xp);
            SaveSystem.Save(player);
            EventBus.Emit(GameEvent.HarvestReady, seed);
        }

        float GetGrowthTime(string seedId)
        {
            return seedId switch {
                "seed_carrot"     => 5f,
                "seed_tomato"     => 8f,
                "seed_pumpkin"    => 20f,
                "seed_sunflower"  => 15f,
                "seed_strawberry" => 12f,
                "seed_blueberry"  => 18f,
                "seed_pepper"     => 10f,
                "seed_mushroom"   => 6f,
                "seed_rose"       => 30f,
                "seed_orchid"     => 60f,
                _ => 10f
            };
        }

        int GetHarvestVels(string seedId)
        {
            return seedId switch {
                "seed_carrot"     => 3,
                "seed_tomato"     => 4,
                "seed_pumpkin"    => 8,
                "seed_sunflower"  => 5,
                "seed_strawberry" => 6,
                "seed_blueberry"  => 7,
                "seed_pepper"     => 4,
                "seed_mushroom"   => 3,
                "seed_rose"       => 10,
                "seed_orchid"     => 20,
                _ => 3
            };
        }

        int GetHarvestXP(string seedId) => GetHarvestVels(seedId) * 3;

        public List<GardenPlotSave> GetPlots() => GameManager.Instance.Player.gardenPlots;
    }
}
