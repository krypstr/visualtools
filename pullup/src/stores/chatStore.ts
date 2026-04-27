import { create } from 'zustand';
import type { Message, Chat } from '../types/models';

interface ChatState {
  activeChats: Record<string, Chat>;
  messages: Record<string, Message[]>;
  isLoading: Record<string, boolean>;
  drafts: Record<string, string>;

  setChat: (chat: Chat) => void;
  setMessages: (chatId: string, messages: Message[]) => void;
  appendMessage: (chatId: string, message: Message) => void;
  deleteMessage: (chatId: string, messageId: string) => void;
  setDraft: (chatId: string, text: string) => void;
  clearDraft: (chatId: string) => void;
  setChatLoading: (chatId: string, loading: boolean) => void;
}

export const useChatStore = create<ChatState>((set) => ({
  activeChats: {},
  messages: {},
  isLoading: {},
  drafts: {},

  setChat: (chat) =>
    set((state) => ({ activeChats: { ...state.activeChats, [chat.id]: chat } })),

  setMessages: (chatId, messages) =>
    set((state) => ({ messages: { ...state.messages, [chatId]: messages } })),

  appendMessage: (chatId, message) =>
    set((state) => ({
      messages: {
        ...state.messages,
        [chatId]: [...(state.messages[chatId] ?? []), message],
      },
    })),

  deleteMessage: (chatId, messageId) =>
    set((state) => ({
      messages: {
        ...state.messages,
        [chatId]: (state.messages[chatId] ?? []).filter((m) => m.id !== messageId),
      },
    })),

  setDraft: (chatId, text) =>
    set((state) => ({ drafts: { ...state.drafts, [chatId]: text } })),

  clearDraft: (chatId) =>
    set((state) => {
      const { [chatId]: _, ...rest } = state.drafts;
      return { drafts: rest };
    }),

  setChatLoading: (chatId, loading) =>
    set((state) => ({ isLoading: { ...state.isLoading, [chatId]: loading } })),
}));
