import React from 'react';
import { TouchableOpacity, Text, StyleSheet, ViewStyle } from 'react-native';
import { Colors, Typography, Radius, Spacing } from '../../constants/theme';

interface TagProps {
  label: string;
  emoji?: string;
  selected?: boolean;
  onPress?: () => void;
  disabled?: boolean;
  style?: ViewStyle;
  accentColor?: string;
}

export default function Tag({
  label,
  emoji,
  selected = false,
  onPress,
  disabled = false,
  style,
  accentColor,
}: TagProps) {
  const Component = onPress ? TouchableOpacity : Text as any;
  const componentProps = onPress
    ? { onPress, disabled, activeOpacity: 0.7 }
    : {};

  const borderColor = selected ? (accentColor ?? Colors.primary) : Colors.surfaceBorder;
  const bgColor = selected
    ? accentColor
      ? `${accentColor}22`
      : `${Colors.primary}22`
    : Colors.surfaceElevated;
  const textColor = selected ? (accentColor ?? Colors.primary) : Colors.textSecondary;

  return (
    <Component
      {...componentProps}
      style={[
        styles.tag,
        { backgroundColor: bgColor, borderColor },
        selected && styles.selected,
        style,
      ]}
    >
      {emoji && <Text style={styles.emoji}>{emoji} </Text>}
      <Text style={[styles.label, { color: textColor }]}>{label}</Text>
    </Component>
  );
}

const styles = StyleSheet.create({
  tag: {
    flexDirection: 'row',
    alignItems: 'center',
    paddingHorizontal: Spacing.md,
    paddingVertical: Spacing.sm - 2,
    borderRadius: Radius.full,
    borderWidth: 1,
    alignSelf: 'flex-start',
  },
  selected: {
    borderWidth: 1.5,
  },
  emoji: {
    fontSize: Typography.sm,
  },
  label: {
    fontSize: Typography.sm,
    fontWeight: Typography.medium,
  },
});
