// ─── City ──────────────────────────────────────────────────────────────────

export type CityId = 'mumbai' | 'delhi_ncr';

export interface City {
  id: CityId;
  name: string;
  displayName: string;
  geoBounds: { north: number; south: number; east: number; west: number };
  timezone: string;
  active: boolean;
}

// ─── Interest Tags ─────────────────────────────────────────────────────────

export type InterestCategory =
  | 'food_drinks'
  | 'nightlife'
  | 'fitness'
  | 'arts_culture'
  | 'gaming'
  | 'music'
  | 'sports'
  | 'study_work'
  | 'shopping'
  | 'travel_explore'
  | 'tech'
  | 'movies_shows';

export interface InterestTag {
  id: string;
  label: string;
  emoji: string;
  category: InterestCategory;
}

// ─── Vibe Tags ─────────────────────────────────────────────────────────────

export type VibeId =
  | 'chill'
  | 'hype'
  | 'artsy'
  | 'nerdy'
  | 'sporty'
  | 'social'
  | 'indie'
  | 'foodie';

export interface VibeTag {
  id: VibeId;
  label: string;
  emoji: string;
  description: string;
  color: string;
}

// ─── User ──────────────────────────────────────────────────────────────────

export type UserStatus = 'active' | 'suspended' | 'deleted';
export type SubscriptionTier = 'free' | 'premium';

export interface UserLocation {
  cityId: CityId;
  lastSeenAt: string;
  geohash: string;
}

export interface UserProfile {
  id: string;
  anonymousHandle: string;
  handleEmoji: string;
  vibes: VibeId[];
  interestTags: string[];
  location: UserLocation;
  subscription: SubscriptionTier;
  createdAt: string;
  lastActiveAt: string;
  status: UserStatus;
  reportCount: number;
  phoneHash: string;
}

// Public projection — what other users see
export interface PublicUserProfile {
  id: string;
  anonymousHandle: string;
  handleEmoji: string;
  vibes: VibeId[];
  interestTags: string[];
  cityId: CityId;
}

// ─── Hangout ───────────────────────────────────────────────────────────────

export type HangoutStatus = 'active' | 'full' | 'cancelled' | 'expired' | 'deleted';
export type HangoutSize = 'duo' | 'small' | 'medium' | 'open';

export interface HangoutLocation {
  placeId: string;
  placeName: string;
  shortName: string;
  cityId: CityId;
  coordinates: { latitude: number; longitude: number };
  geohash: string;
}

export interface Hangout {
  id: string;
  creatorId: string;
  description: string;
  location: HangoutLocation;
  hangoutTime: string;
  createdAt: string;
  expiresAt: string;
  status: HangoutStatus;
  size: HangoutSize;
  maxCapacity: number | null;
  currentCapacity: number;
  vibes: VibeId[];
  interestTag: string;
  waitlistCount: number;
  chatId: string;
}

export interface HangoutCard extends Hangout {
  distanceMeters: number | null;
  creatorPublicProfile: PublicUserProfile;
  sharedInterests: string[];
}

// ─── Match ─────────────────────────────────────────────────────────────────

export type MatchStatus = 'suggested' | 'pending' | 'mutual' | 'passed' | 'expired';

export interface Match {
  id: string;
  userAId: string;
  userBId: string;
  sharedInterests: string[];
  sharedVibes: VibeId[];
  compatibilityScore: number;
  status: MatchStatus;
  userAAction: 'connect' | 'pass' | null;
  userBAction: 'connect' | 'pass' | null;
  createdAt: string;
  mutualAt: string | null;
  chatId: string | null;
  expiresAt: string;
  otherUser?: PublicUserProfile;
}

// ─── Chat & Messages ───────────────────────────────────────────────────────

export type ChatType = 'hangout_group' | 'match_dm';
export type ChatStatus = 'active' | 'archived' | 'deleted';

export interface Chat {
  id: string;
  type: ChatType;
  referenceId: string;
  participantIds: string[];
  createdAt: string;
  archivedAt: string | null;
  status: ChatStatus;
  lastMessageAt: string | null;
  messageCount: number;
}

export type MessageStatus = 'sent' | 'delivered' | 'read' | 'deleted';

export interface Message {
  id: string;
  chatId: string;
  senderId: string;
  senderHandle: string;
  senderEmoji: string;
  content: string;
  sentAt: string;
  status: MessageStatus;
  replyToId: string | null;
  flagged: boolean;
}

// ─── Reports ───────────────────────────────────────────────────────────────

export type ReportCategory =
  | 'spam'
  | 'harassment'
  | 'inappropriate_content'
  | 'fake_location'
  | 'underage_suspicion'
  | 'other';

export interface Report {
  id: string;
  reporterId: string;
  reportedUserId: string | null;
  reportedHangoutId: string | null;
  reportedMessageId: string | null;
  category: ReportCategory;
  description: string | null;
  createdAt: string;
  resolved: boolean;
  resolvedAt: string | null;
  moderatorNote: string | null;
}

// ─── Notifications ─────────────────────────────────────────────────────────

export type NotificationType =
  | 'match_suggestion'
  | 'match_mutual'
  | 'hangout_join'
  | 'hangout_full'
  | 'hangout_cancelled'
  | 'new_message'
  | 'system';

export interface AppNotification {
  id: string;
  userId: string;
  type: NotificationType;
  title: string;
  body: string;
  referenceId: string | null;
  read: boolean;
  createdAt: string;
}

// ─── Onboarding State ──────────────────────────────────────────────────────

export interface OnboardingState {
  phone: string;
  cityId: CityId | null;
  interestTags: string[];
  vibes: VibeId[];
  locationGranted: boolean;
}
