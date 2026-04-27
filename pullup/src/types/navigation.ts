import type { NativeStackScreenProps } from '@react-navigation/native-stack';
import type { BottomTabScreenProps } from '@react-navigation/bottom-tabs';

// ─── Auth Stack ────────────────────────────────────────────────────────────

export type AuthStackParamList = {
  Splash: undefined;
  PhoneEntry: undefined;
  OTPVerification: { phone: string };
  CitySelection: undefined;
  InterestTagSelection: undefined;
  VibeSetup: undefined;
  LocationPermission: undefined;
};

// ─── Bottom Tabs ───────────────────────────────────────────────────────────

export type BottomTabParamList = {
  Feed: undefined;
  Match: undefined;
  Notifications: undefined;
  Profile: undefined;
};

// ─── Main Stack (wraps tabs + modal screens) ───────────────────────────────

export type MainStackParamList = {
  Tabs: { screen?: keyof BottomTabParamList };
  HangoutDetail: { hangoutId: string };
  CreateHangout: undefined;
  LocationPicker: { onSelect: (location: import('./models').HangoutLocation) => void };
  PostedConfirmation: { hangoutId: string };
  JoinConfirmed: { hangoutId: string; chatId: string };
  GroupChat: { chatId: string; hangoutId: string };
  MutualMatch: { matchId: string };
  MatchChat: { chatId: string; matchId: string };
  MyMatches: undefined;
  MyHangouts: undefined;
  EditProfile: undefined;
  Settings: undefined;
  BlockedUsers: undefined;
  Report: { userId?: string; hangoutId?: string; messageId?: string };
  PremiumUpgrade: { source?: string };
  PremiumWelcome: undefined;
};

// ─── Root Param List ───────────────────────────────────────────────────────

export type RootStackParamList = {
  Auth: undefined;
  Main: undefined;
};

// ─── Screen Props Helpers ──────────────────────────────────────────────────

export type AuthScreenProps<T extends keyof AuthStackParamList> = NativeStackScreenProps<
  AuthStackParamList,
  T
>;

export type MainScreenProps<T extends keyof MainStackParamList> = NativeStackScreenProps<
  MainStackParamList,
  T
>;

export type TabScreenProps<T extends keyof BottomTabParamList> = BottomTabScreenProps<
  BottomTabParamList,
  T
>;
