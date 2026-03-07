namespace Veloria.Ads
{
    public static class AdConstants
    {
        // ─── TEST IDs (safe during development — never charge real money) ───
        public const string APP_ID_IOS     = "ca-app-pub-3940256099942544~1458002511";
        public const string APP_ID_ANDROID = "ca-app-pub-3940256099942544~3347511713";

        public const string REWARDED_IOS       = "ca-app-pub-3940256099942544/1712485313";
        public const string REWARDED_ANDROID   = "ca-app-pub-3940256099942544/5224354917";

        public const string BANNER_IOS         = "ca-app-pub-3940256099942544/2934735716";
        public const string BANNER_ANDROID     = "ca-app-pub-3940256099942544/6300978111";

        public const string INTERSTITIAL_IOS   = "ca-app-pub-3940256099942544/4411468910";
        public const string INTERSTITIAL_ANDROID = "ca-app-pub-3940256099942544/1033173712";

        // ─── PRODUCTION IDs (replace before App Store / Google Play submission) ───
        // public const string APP_ID_IOS      = "ca-app-pub-XXXXXXXXXXXXXXXX~XXXXXXXXXX";
        // public const string APP_ID_ANDROID  = "ca-app-pub-XXXXXXXXXXXXXXXX~XXXXXXXXXX";
        // public const string REWARDED_IOS    = "ca-app-pub-XXXXXXXXXXXXXXXX/XXXXXXXXXX";
        // public const string REWARDED_ANDROID = "ca-app-pub-XXXXXXXXXXXXXXXX/XXXXXXXXXX";

        // ─── Reward values ───
        public const int VELS_PER_REWARDED_AD  = 10;   // Vels earned per full rewarded ad
        public const int MAX_REWARDED_ADS_PER_DAY = 20; // Daily cap to prevent abuse
    }
}
