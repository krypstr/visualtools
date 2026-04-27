export const Limits = {
  // Hangout posts
  MAX_ACTIVE_POSTS_FREE: 3,
  MAX_ACTIVE_POSTS_PREMIUM: Infinity,

  // Match suggestions per day
  DAILY_MATCHES_FREE: 10,
  DAILY_MATCHES_PREMIUM: 30,

  // Join hangout per day
  DAILY_JOINS_FREE: 10,
  DAILY_JOINS_PREMIUM: 20,

  // Messages per hour per chat
  MESSAGES_PER_HOUR_FREE: 60,
  MESSAGES_PER_HOUR_PREMIUM: 120,

  // Connect (match) actions per day
  DAILY_CONNECTS_FREE: 20,
  DAILY_CONNECTS_PREMIUM: 50,

  // Reports
  DAILY_REPORTS: 5,

  // OTP
  OTP_REQUESTS_PER_HOUR: 5,
  OTP_RESEND_COOLDOWN_SECONDS: 30,

  // Handle regeneration
  HANDLE_REGEN_PER_WEEK: 2,

  // Profile
  MIN_INTEREST_TAGS: 3,
  MAX_INTEREST_TAGS: 8,
  MIN_VIBES: 1,
  MAX_VIBES: 3,

  // Hangout
  DESCRIPTION_MAX_CHARS: 120,
  HANGOUT_MAX_HOURS_AHEAD: 24,
  CHAT_ARCHIVE_HOURS_FREE: 2,
  CHAT_ARCHIVE_DAYS_PREMIUM: 7,

  // New account cooldown before posting
  NEW_ACCOUNT_POST_COOLDOWN_HOURS: 48,

  // Match expiry
  MATCH_EXPIRY_HOURS: 48,

  // Moderation thresholds
  AUTO_HIDE_REPORTS_THRESHOLD: 3,
  AUTO_SUSPEND_REPORTS_THRESHOLD: 5,
  AUTO_SUSPEND_REPORTS_WINDOW_DAYS: 7,
} as const;
