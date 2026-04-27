import { Colors } from './theme';
import type { VibeTag } from '../types/models';

export const VIBES: VibeTag[] = [
  {
    id: 'chill',
    label: 'Chill',
    emoji: '🌊',
    description: 'Low-key, easy vibes only',
    color: Colors.vibeChill,
  },
  {
    id: 'hype',
    label: 'Hype',
    emoji: '🔥',
    description: 'High energy, let\'s go',
    color: Colors.vibeHype,
  },
  {
    id: 'artsy',
    label: 'Artsy',
    emoji: '🎨',
    description: 'Creative, expressive, original',
    color: Colors.vibeArtsy,
  },
  {
    id: 'nerdy',
    label: 'Nerdy',
    emoji: '🧠',
    description: 'Deep convos, big ideas',
    color: Colors.vibeNerdy,
  },
  {
    id: 'sporty',
    label: 'Sporty',
    emoji: '⚡',
    description: 'Active, outdoorsy, physical',
    color: Colors.vibeSporty,
  },
  {
    id: 'social',
    label: 'Social',
    emoji: '✨',
    description: 'Connector, loves people',
    color: Colors.vibeSocial,
  },
  {
    id: 'indie',
    label: 'Indie',
    emoji: '🎸',
    description: 'Alternative, niche, different',
    color: Colors.vibeIndie,
  },
  {
    id: 'foodie',
    label: 'Foodie',
    emoji: '🍜',
    description: 'Food is the plan',
    color: Colors.vibeFoodie,
  },
];

export const VIBE_MAP = Object.fromEntries(VIBES.map((v) => [v.id, v])) as Record<string, VibeTag>;
