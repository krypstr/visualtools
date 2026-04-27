import React from 'react';
import { View, Text, StyleSheet } from 'react-native';
import { Colors, Typography, Radius, Spacing } from '../../constants/theme';

interface ProgressBarProps {
  current: number;
  max: number | null;
  showLabel?: boolean;
}

export default function ProgressBar({ current, max, showLabel = true }: ProgressBarProps) {
  const isOpen = max === null;
  const pct = isOpen ? 0 : Math.min(current / max, 1);
  const isFull = !isOpen && pct >= 1;

  const barColor = isFull
    ? Colors.error
    : pct > 0.75
    ? Colors.warning
    : Colors.success;

  const label = isOpen
    ? `${current} going`
    : isFull
    ? 'Full'
    : `${current}/${max} going`;

  return (
    <View style={styles.container}>
      {!isOpen && (
        <View style={styles.track}>
          <View style={[styles.fill, { width: `${pct * 100}%`, backgroundColor: barColor }]} />
        </View>
      )}
      {showLabel && (
        <Text style={[styles.label, { color: isFull ? Colors.error : Colors.textSecondary }]}>
          {label}
        </Text>
      )}
    </View>
  );
}

const styles = StyleSheet.create({
  container: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: Spacing.sm,
  },
  track: {
    flex: 1,
    height: 4,
    backgroundColor: Colors.surfaceBorder,
    borderRadius: Radius.full,
    overflow: 'hidden',
  },
  fill: {
    height: '100%',
    borderRadius: Radius.full,
  },
  label: {
    fontSize: Typography.xs,
    fontWeight: Typography.medium,
  },
});
