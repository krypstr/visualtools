using UnityEngine;
using GoogleMobileAds.Api;
using System;
using Veloria.Core;

namespace Veloria.Ads
{
    /// <summary>
    /// Singleton that manages all AdMob ad units.
    /// Handles rewarded ads (Vels), banner ads, and interstitials.
    /// </summary>
    public class AdManager : MonoBehaviour
    {
        public static AdManager Instance { get; private set; }

        private RewardedAd  _rewardedAd;
        private BannerView  _bannerView;
        private InterstitialAd _interstitialAd;

        private int _rewardedAdsWatchedToday = 0;
        private string _lastAdDate = "";

        public bool IsRewardedAdReady => _rewardedAd != null && _rewardedAd.CanShowAd();
        public int  RemainingRewardedAds => AdConstants.MAX_REWARDED_ADS_PER_DAY - _rewardedAdsWatchedToday;

        void Awake()
        {
            if (Instance != null && Instance != this) { Destroy(gameObject); return; }
            Instance = this;
        }

        void Start()
        {
            ResetDailyCountIfNeeded();

            string appId = Application.platform == RuntimePlatform.IPhonePlayer
                ? AdConstants.APP_ID_IOS : AdConstants.APP_ID_ANDROID;

            MobileAds.Initialize(status =>
            {
                Debug.Log("[AdManager] Google Mobile Ads initialised.");
                LoadRewardedAd();
                LoadInterstitialAd();
                ShowBannerAd();
            });
        }

        // ─── Rewarded Ads ─────────────────────────────────────────────────────

        void LoadRewardedAd()
        {
            _rewardedAd?.Destroy();
            string id = Application.platform == RuntimePlatform.IPhonePlayer
                ? AdConstants.REWARDED_IOS : AdConstants.REWARDED_ANDROID;

            var request = new AdRequest();
            RewardedAd.Load(id, request, (ad, error) =>
            {
                if (error != null) { Debug.LogWarning($"[AdManager] Rewarded load failed: {error}"); return; }
                _rewardedAd = ad;
                RegisterRewardedCallbacks();
                Debug.Log("[AdManager] Rewarded ad loaded.");
            });
        }

        void RegisterRewardedCallbacks()
        {
            _rewardedAd.OnAdFullScreenContentClosed += () =>
            {
                Debug.Log("[AdManager] Rewarded ad closed. Reloading.");
                LoadRewardedAd();
            };
            _rewardedAd.OnAdFullScreenContentFailed += (err) =>
            {
                Debug.LogWarning($"[AdManager] Rewarded failed to open: {err}");
                LoadRewardedAd();
            };
        }

        public void ShowRewardedAd(Action<bool> onComplete = null)
        {
            ResetDailyCountIfNeeded();
            if (_rewardedAdsWatchedToday >= AdConstants.MAX_REWARDED_ADS_PER_DAY)
            {
                Debug.LogWarning("[AdManager] Daily rewarded ad cap reached.");
                onComplete?.Invoke(false);
                return;
            }

            if (!IsRewardedAdReady)
            {
                Debug.LogWarning("[AdManager] Rewarded ad not ready yet.");
                onComplete?.Invoke(false);
                LoadRewardedAd();
                return;
            }

            _rewardedAd.Show(reward =>
            {
                _rewardedAdsWatchedToday++;
                GameManager.Instance.Currency.AddVels(AdConstants.VELS_PER_REWARDED_AD, "Rewarded Ad");
                EventBus.Emit(GameEvent.AdRewardEarned, AdConstants.VELS_PER_REWARDED_AD);
                onComplete?.Invoke(true);
            });
        }

        // ─── Banner Ads ───────────────────────────────────────────────────────

        void ShowBannerAd()
        {
            string id = Application.platform == RuntimePlatform.IPhonePlayer
                ? AdConstants.BANNER_IOS : AdConstants.BANNER_ANDROID;

            _bannerView = new BannerView(id, AdSize.Banner, AdPosition.Bottom);
            _bannerView.LoadAd(new AdRequest());
        }

        public void HideBanner()  => _bannerView?.Hide();
        public void ShowBanner()  => _bannerView?.Show();

        // ─── Interstitial Ads ─────────────────────────────────────────────────

        void LoadInterstitialAd()
        {
            _interstitialAd?.Destroy();
            string id = Application.platform == RuntimePlatform.IPhonePlayer
                ? AdConstants.INTERSTITIAL_IOS : AdConstants.INTERSTITIAL_ANDROID;

            InterstitialAd.Load(id, new AdRequest(), (ad, error) =>
            {
                if (error != null) { Debug.LogWarning($"[AdManager] Interstitial load failed: {error}"); return; }
                _interstitialAd = ad;
                _interstitialAd.OnAdFullScreenContentClosed += LoadInterstitialAd;
            });
        }

        public void ShowInterstitialAd()
        {
            if (_interstitialAd != null && _interstitialAd.CanShowAd())
                _interstitialAd.Show();
        }

        // ─── Helpers ──────────────────────────────────────────────────────────

        void ResetDailyCountIfNeeded()
        {
            string today = DateTime.UtcNow.ToString("yyyy-MM-dd");
            if (_lastAdDate != today) { _rewardedAdsWatchedToday = 0; _lastAdDate = today; }
        }

        void OnDestroy()
        {
            _bannerView?.Destroy();
            _rewardedAd?.Destroy();
            _interstitialAd?.Destroy();
        }
    }
}
