const ADJECTIVES = [
  'Cosmic', 'Neon', 'Velvet', 'Storm', 'Ocean', 'Ember', 'Lunar', 'Solar',
  'Mystic', 'Urban', 'Golden', 'Silver', 'Wild', 'Quiet', 'Vivid', 'Hazy',
  'Chill', 'Bold', 'Soft', 'Sharp', 'Deep', 'Fluid', 'Bright', 'Dark',
  'Indie', 'Retro', 'Fresh', 'Raw', 'Pure', 'Dusk', 'Dawn', 'Hype',
];

const NOUNS = [
  'Drift', 'Wave', 'Spark', 'Echo', 'Pulse', 'Glow', 'Bloom', 'Shade',
  'Vibe', 'Flow', 'Rush', 'Haze', 'Mist', 'Flame', 'Frost', 'Blaze',
  'Crest', 'Tide', 'Flare', 'Beam', 'Trace', 'Surge', 'Shift', 'Glint',
  'Storm', 'Cloud', 'Rain', 'Wind', 'Soul', 'Mind', 'Heart', 'Zest',
];

const EMOJIS = [
  '🌊', '🔥', '🌙', '⭐', '🎨', '🎸', '🌿', '🦋',
  '🌸', '🍂', '🌅', '🎭', '🎵', '🌈', '🦄', '🐋',
  '🌺', '🦁', '🦊', '🐺', '🌻', '🍄', '🦅', '🌠',
];

export function generateHandle(): { handle: string; emoji: string } {
  const adj = ADJECTIVES[Math.floor(Math.random() * ADJECTIVES.length)];
  const noun = NOUNS[Math.floor(Math.random() * NOUNS.length)];
  const num = Math.floor(Math.random() * 90) + 10; // 10-99
  const emoji = EMOJIS[Math.floor(Math.random() * EMOJIS.length)];

  return {
    handle: `${adj}${noun}_${num}`,
    emoji,
  };
}
