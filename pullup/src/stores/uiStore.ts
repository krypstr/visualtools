import { create } from 'zustand';

export type ToastVariant = 'success' | 'error' | 'info' | 'warning';

interface Toast {
  id: string;
  message: string;
  variant: ToastVariant;
}

interface UiState {
  toasts: Toast[];
  isGlobalLoading: boolean;
  activeBottomSheet: string | null;

  showToast: (message: string, variant?: ToastVariant) => void;
  dismissToast: (id: string) => void;
  setGlobalLoading: (loading: boolean) => void;
  openBottomSheet: (id: string) => void;
  closeBottomSheet: () => void;
}

export const useUiStore = create<UiState>((set) => ({
  toasts: [],
  isGlobalLoading: false,
  activeBottomSheet: null,

  showToast: (message, variant = 'info') => {
    const id = Date.now().toString();
    set((state) => ({ toasts: [...state.toasts, { id, message, variant }] }));
    setTimeout(() => {
      set((state) => ({ toasts: state.toasts.filter((t) => t.id !== id) }));
    }, 3500);
  },

  dismissToast: (id) =>
    set((state) => ({ toasts: state.toasts.filter((t) => t.id !== id) })),

  setGlobalLoading: (isGlobalLoading) => set({ isGlobalLoading }),

  openBottomSheet: (id) => set({ activeBottomSheet: id }),

  closeBottomSheet: () => set({ activeBottomSheet: null }),
}));
