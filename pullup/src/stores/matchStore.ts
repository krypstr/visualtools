import { create } from 'zustand';
import type { Match } from '../types/models';

interface MatchState {
  suggestions: Match[];
  mutualMatches: Match[];
  isLoading: boolean;
  currentIndex: number;

  setSuggestions: (matches: Match[]) => void;
  setMutualMatches: (matches: Match[]) => void;
  addMutualMatch: (match: Match) => void;
  removeSuggestion: (id: string) => void;
  advanceIndex: () => void;
  resetIndex: () => void;
  setLoading: (loading: boolean) => void;
}

export const useMatchStore = create<MatchState>((set) => ({
  suggestions: [],
  mutualMatches: [],
  isLoading: false,
  currentIndex: 0,

  setSuggestions: (suggestions) => set({ suggestions, currentIndex: 0 }),
  setMutualMatches: (mutualMatches) => set({ mutualMatches }),
  addMutualMatch: (match) =>
    set((state) => ({ mutualMatches: [match, ...state.mutualMatches] })),
  removeSuggestion: (id) =>
    set((state) => ({
      suggestions: state.suggestions.filter((m) => m.id !== id),
    })),
  advanceIndex: () => set((state) => ({ currentIndex: state.currentIndex + 1 })),
  resetIndex: () => set({ currentIndex: 0 }),
  setLoading: (isLoading) => set({ isLoading }),
}));
