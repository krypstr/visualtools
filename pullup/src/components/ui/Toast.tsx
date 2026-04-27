import React from 'react';
import { View, Text, StyleSheet } from 'react-native';
import { useSafeAreaInsets } from 'react-native-safe-area-context';
import { Colors, Typography, Radius, Spacing } from '../../constants/theme';
import { useUiStore, type ToastVariant } from '../../stores/uiStore';

const VARIANT_COLORS: Record<ToastVariant, string> = {
  success: Colors.success,
  error: Colors.error,
  info: Colors.info,
  warning: Colors.warning,
};

const VARIANT_ICONS: Record<ToastVariant, string> = {
  success: '✅',
  error: '❌',
  info: 'ℹ️',
  warning: '⚠️',
};

export default function ToastContainer() {
  const { toasts } = useUiStore();
  const insets = useSafeAreaInsets();

  if (toasts.length === 0) return null;

  return (
    <View style={[styles.container, { top: insets.top + Spacing.md }]} pointerEvents="none">
      {toasts.map((toast) => (
        <View
          key={toast.id}
          style={[styles.toast, { borderLeftColor: VARIANT_COLORS[toast.variant] }]}
        >
          <Text style={styles.icon}>{VARIANT_ICONS[toast.variant]}</Text>
          <Text style={styles.message} numberOfLines={2}>
            {toast.message}
          </Text>
        </View>
      ))}
    </View>
  );
}

const styles = StyleSheet.create({
  container: {
    position: 'absolute',
    left: Spacing.lg,
    right: Spacing.lg,
    zIndex: 9999,
    gap: Spacing.sm,
  },
  toast: {
    flexDirection: 'row',
    alignItems: 'center',
    backgroundColor: Colors.surfaceElevated,
    borderRadius: Radius.lg,
    borderLeftWidth: 4,
    paddingHorizontal: Spacing.lg,
    paddingVertical: Spacing.md,
    gap: Spacing.sm,
    shadowColor: '#000',
    shadowOffset: { width: 0, height: 4 },
    shadowOpacity: 0.3,
    shadowRadius: 8,
    elevation: 8,
  },
  icon: {
    fontSize: 16,
  },
  message: {
    flex: 1,
    fontSize: Typography.sm,
    fontWeight: Typography.medium,
    color: Colors.textPrimary,
  },
});
