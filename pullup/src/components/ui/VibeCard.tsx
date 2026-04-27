import React from 'react';
import { TouchableOpacity, Text, View, StyleSheet } from 'react-native';
import { Colors, Typography, Radius, Spacing } from '../../constants/theme';
import type { VibeTag } from '../../types/models';

interface VibeCardProps {
  vibe: VibeTag;
  selected: boolean;
  onPress: () => void;
}

export default function VibeCard({ vibe, selected, onPress }: VibeCardProps) {
  return (
    <TouchableOpacity
      onPress={onPress}
      activeOpacity={0.8}
      style={[
        styles.card,
        { borderColor: selected ? vibe.color : Colors.surfaceBorder },
        selected && { backgroundColor: `${vibe.color}18` },
      ]}
    >
      <View style={[styles.emojiWrap, { backgroundColor: `${vibe.color}22` }]}>
        <Text style={styles.emoji}>{vibe.emoji}</Text>
      </View>
      <Text style={[styles.label, selected && { color: vibe.color }]}>{vibe.label}</Text>
      <Text style={styles.description}>{vibe.description}</Text>
      {selected && (
        <View style={[styles.checkBadge, { backgroundColor: vibe.color }]}>
          <Text style={styles.checkText}>✓</Text>
        </View>
      )}
    </TouchableOpacity>
  );
}

const styles = StyleSheet.create({
  card: {
    flex: 1,
    minWidth: '44%',
    backgroundColor: Colors.surfaceElevated,
    borderRadius: Radius.xl,
    borderWidth: 1.5,
    padding: Spacing.lg,
    alignItems: 'center',
    gap: Spacing.sm,
  },
  emojiWrap: {
    width: 52,
    height: 52,
    borderRadius: Radius.lg,
    alignItems: 'center',
    justifyContent: 'center',
  },
  emoji: {
    fontSize: 28,
  },
  label: {
    fontSize: Typography.md,
    fontWeight: Typography.bold,
    color: Colors.textPrimary,
  },
  description: {
    fontSize: Typography.xs,
    color: Colors.textMuted,
    textAlign: 'center',
  },
  checkBadge: {
    position: 'absolute',
    top: Spacing.sm,
    right: Spacing.sm,
    width: 22,
    height: 22,
    borderRadius: Radius.full,
    alignItems: 'center',
    justifyContent: 'center',
  },
  checkText: {
    color: '#fff',
    fontSize: Typography.xs,
    fontWeight: Typography.bold,
  },
});
