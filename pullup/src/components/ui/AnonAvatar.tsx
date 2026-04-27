import React from 'react';
import { View, Text, StyleSheet } from 'react-native';
import { Colors, Typography, Radius, Spacing } from '../../constants/theme';
import { VIBE_MAP } from '../../constants/vibes';
import type { VibeId } from '../../types/models';

interface AnonAvatarProps {
  handle: string;
  emoji: string;
  vibes?: VibeId[];
  size?: 'sm' | 'md' | 'lg';
  showHandle?: boolean;
}

export default function AnonAvatar({
  handle,
  emoji,
  vibes = [],
  size = 'md',
  showHandle = true,
}: AnonAvatarProps) {
  const primaryVibe = vibes[0] ? VIBE_MAP[vibes[0]] : null;
  const accentColor = primaryVibe?.color ?? Colors.primary;

  const avatarSize = size === 'sm' ? 36 : size === 'md' ? 48 : 64;
  const emojiSize = size === 'sm' ? 18 : size === 'md' ? 24 : 32;

  return (
    <View style={styles.container}>
      <View
        style={[
          styles.avatar,
          { width: avatarSize, height: avatarSize, borderRadius: avatarSize / 2 },
          { backgroundColor: `${accentColor}22`, borderColor: `${accentColor}55` },
        ]}
      >
        <Text style={{ fontSize: emojiSize }}>{emoji}</Text>
      </View>
      {showHandle && (
        <Text style={[styles.handle, size === 'sm' && styles.handleSm]} numberOfLines={1}>
          {handle}
        </Text>
      )}
    </View>
  );
}

const styles = StyleSheet.create({
  container: {
    alignItems: 'center',
    gap: Spacing.xs,
  },
  avatar: {
    alignItems: 'center',
    justifyContent: 'center',
    borderWidth: 1,
  },
  handle: {
    fontSize: Typography.sm,
    fontWeight: Typography.medium,
    color: Colors.textSecondary,
    maxWidth: 120,
  },
  handleSm: {
    fontSize: Typography.xs,
  },
});
