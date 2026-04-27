import { create } from 'zustand';
import type { HangoutCard } from '../types/models';
import type { CityId } from '../types/models';

type FeedMode = 'city' | 'nearby';

interface FeedFilters {
  interestTag: string | null;
  vibe: string | null;
  timeWindowHours: number | null;
}

interface FeedState {
  hangouts: HangoutCard[];
  mode: FeedMode;
  filters: FeedFilters;
  cursor: string | null;
  hasMore: boolean;
  isLoading: boolean;
  isRefreshing: boolean;
  cityId: CityId | null;

  setHangouts: (hangouts: HangoutCard[]) => void;
  appendHangouts: (hangouts: HangoutCard[]) => void;
  removeHangout: (id: string) => void;
  setMode: (mode: FeedMode) => void;
  setFilters: (filters: Partial<FeedFilters>) => void;
  resetFilters: () => void;
  setCursor: (cursor: string | null) => void;
  setHasMore: (hasMore: boolean) => void;
  setLoading: (loading: boolean) => void;
  setRefreshing: (refreshing: boolean) => void;
  setCityId: (cityId: CityId) => void;
}

const defaultFilters: FeedFilters = {
  interestTag: null,
  vibe: null,
  timeWindowHours: null,
};

export const useFeedStore = create<FeedState>((set) => ({
  hangouts: [],
  mode: 'city',
  filters: defaultFilters,
  cursor: null,
  hasMore: true,
  isLoading: false,
  isRefreshing: false,
  cityId: null,

  setHangouts: (hangouts) => set({ hangouts }),
  appendHangouts: (hangouts) =>
    set((state) => ({ hangouts: [...state.hangouts, ...hangouts] })),
  removeHangout: (id) =>
    set((state) => ({ hangouts: state.hangouts.filter((h) => h.id !== id) })),
  setMode: (mode) => set({ mode }),
  setFilters: (filters) =>
    set((state) => ({ filters: { ...state.filters, ...filters } })),
  resetFilters: () => set({ filters: defaultFilters }),
  setCursor: (cursor) => set({ cursor }),
  setHasMore: (hasMore) => set({ hasMore }),
  setLoading: (isLoading) => set({ isLoading }),
  setRefreshing: (isRefreshing) => set({ isRefreshing }),
  setCityId: (cityId) => set({ cityId }),
}));
