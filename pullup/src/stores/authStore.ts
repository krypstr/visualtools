import { create } from 'zustand';
import { persist, createJSONStorage } from 'zustand/middleware';
import { MMKV } from 'react-native-mmkv';

const mmkv = new MMKV({ id: 'auth-store' });

const mmkvStorage = {
  getItem: (key: string) => mmkv.getString(key) ?? null,
  setItem: (key: string, value: string) => mmkv.set(key, value),
  removeItem: (key: string) => mmkv.delete(key),
};

interface AuthState {
  userId: string | null;
  accessToken: string | null;
  refreshToken: string | null;
  isAuthenticated: boolean;
  onboardingComplete: boolean;
  phone: string | null;

  setSession: (params: {
    userId: string;
    accessToken: string;
    refreshToken: string;
    phone: string;
  }) => void;
  setOnboardingComplete: (value: boolean) => void;
  clearSession: () => void;
}

export const useAuthStore = create<AuthState>()(
  persist(
    (set) => ({
      userId: null,
      accessToken: null,
      refreshToken: null,
      isAuthenticated: false,
      onboardingComplete: false,
      phone: null,

      setSession: ({ userId, accessToken, refreshToken, phone }) =>
        set({ userId, accessToken, refreshToken, isAuthenticated: true, phone }),

      setOnboardingComplete: (value) => set({ onboardingComplete: value }),

      clearSession: () =>
        set({
          userId: null,
          accessToken: null,
          refreshToken: null,
          isAuthenticated: false,
          onboardingComplete: false,
          phone: null,
        }),
    }),
    {
      name: 'auth-storage',
      storage: createJSONStorage(() => mmkvStorage),
    },
  ),
);
