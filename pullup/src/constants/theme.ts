export const Colors = {
  // Brand
  primary: '#6C63FF',
  primaryDark: '#5A52E0',
  primaryLight: '#8B85FF',
  accent: '#FF6584',
  accentAlt: '#43CFBA',

  // Background — dark first
  background: '#0D0D14',
  surface: '#16161F',
  surfaceElevated: '#1E1E2A',
  surfaceBorder: '#2A2A3A',

  // Text
  textPrimary: '#F4F4FF',
  textSecondary: '#9292A8',
  textMuted: '#5C5C72',
  textInverse: '#0D0D14',

  // Semantic
  success: '#4ADE80',
  warning: '#FACC15',
  error: '#F87171',
  info: '#60A5FA',

  // Vibe palette (one per vibe)
  vibeChill: '#43CFBA',
  vibeHype: '#FF6584',
  vibeArtsy: '#C084FC',
  vibeNerdy: '#60A5FA',
  vibeSporty: '#4ADE80',
  vibeSocial: '#FACC15',
  vibeIndie: '#F97316',
  vibeFoodie: '#FB7185',

  // Gradients (as tuple pairs for LinearGradient)
  gradientPrimary: ['#6C63FF', '#C084FC'] as [string, string],
  gradientAccent: ['#FF6584', '#FACC15'] as [string, string],
  gradientSurface: ['#16161F', '#1E1E2A'] as [string, string],
  gradientChill: ['#43CFBA', '#60A5FA'] as [string, string],
  gradientHype: ['#FF6584', '#FACC15'] as [string, string],
} as const;

export const Spacing = {
  xs: 4,
  sm: 8,
  md: 12,
  lg: 16,
  xl: 24,
  xxl: 32,
  xxxl: 48,
} as const;

export const Radius = {
  sm: 8,
  md: 12,
  lg: 16,
  xl: 20,
  xxl: 28,
  full: 9999,
} as const;

export const Typography = {
  // Font sizes
  xs: 11,
  sm: 13,
  base: 15,
  md: 17,
  lg: 20,
  xl: 24,
  xxl: 30,
  xxxl: 38,
  display: 48,

  // Font weights (React Native uses string literals)
  regular: '400' as const,
  medium: '500' as const,
  semibold: '600' as const,
  bold: '700' as const,
  extrabold: '800' as const,

  // Line heights
  tight: 1.2,
  normal: 1.5,
  relaxed: 1.7,
} as const;

export const Shadows = {
  sm: {
    shadowColor: Colors.primary,
    shadowOffset: { width: 0, height: 2 },
    shadowOpacity: 0.15,
    shadowRadius: 4,
    elevation: 2,
  },
  md: {
    shadowColor: Colors.primary,
    shadowOffset: { width: 0, height: 4 },
    shadowOpacity: 0.2,
    shadowRadius: 8,
    elevation: 4,
  },
  lg: {
    shadowColor: Colors.primary,
    shadowOffset: { width: 0, height: 8 },
    shadowOpacity: 0.25,
    shadowRadius: 16,
    elevation: 8,
  },
} as const;
