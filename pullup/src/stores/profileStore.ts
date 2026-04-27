import { create } from 'zustand';
import { persist, createJSONStorage } from 'zustand/middleware';
import { MMKV } from 'react-native-mmkv';
import type { UserProfile, CityId, VibeId, OnboardingState } from '../types/models';

const mmkv = new MMKV({ id: 'profile-store' });

const mmkvStorage = {
  getItem: (key: string) => mmkv.getString(key) ?? null,
  setItem: (key: string, value: string) => mmkv.set(key, value),
  removeItem: (key: string) => mmkv.delete(key),
};

interface ProfileState {
  profile: UserProfile | null;
  onboarding: OnboardingState;

  setProfile: (profile: UserProfile) => void;
  updateProfile: (partial: Partial<UserProfile>) => void;
  clearProfile: () => void;

  // Onboarding helpers
  setOnboardingPhone: (phone: string) => void;
  setOnboardingCity: (cityId: CityId) => void;
  setOnboardingInterests: (tags: string[]) => void;
  setOnboardingVibes: (vibes: VibeId[]) => void;
  setOnboardingLocation: (granted: boolean) => void;
  resetOnboarding: () => void;
}

const defaultOnboarding: OnboardingState = {
  phone: '',
  cityId: null,
  interestTags: [],
  vibes: [],
  locationGranted: false,
};

export const useProfileStore = create<ProfileState>()(
  persist(
    (set) => ({
      profile: null,
      onboarding: defaultOnboarding,

      setProfile: (profile) => set({ profile }),

      updateProfile: (partial) =>
        set((state) => ({
          profile: state.profile ? { ...state.profile, ...partial } : null,
        })),

      clearProfile: () => set({ profile: null, onboarding: defaultOnboarding }),

      setOnboardingPhone: (phone) =>
        set((state) => ({ onboarding: { ...state.onboarding, phone } })),

      setOnboardingCity: (cityId) =>
        set((state) => ({ onboarding: { ...state.onboarding, cityId } })),

      setOnboardingInterests: (interestTags) =>
        set((state) => ({ onboarding: { ...state.onboarding, interestTags } })),

      setOnboardingVibes: (vibes) =>
        set((state) => ({ onboarding: { ...state.onboarding, vibes } })),

      setOnboardingLocation: (locationGranted) =>
        set((state) => ({ onboarding: { ...state.onboarding, locationGranted } })),

      resetOnboarding: () => set({ onboarding: defaultOnboarding }),
    }),
    {
      name: 'profile-storage',
      storage: createJSONStorage(() => mmkvStorage),
    },
  ),
);
