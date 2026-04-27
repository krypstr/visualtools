import React, { useState } from 'react';
import { View, Text, StyleSheet } from 'react-native';
import * as Location from 'expo-location';
import type { AuthScreenProps } from '../../types/navigation';
import { Colors, Typography, Spacing, Radius } from '../../constants/theme';
import Button from '../../components/ui/Button';
import SafeAreaWrapper from '../../components/shared/SafeAreaWrapper';
import { useProfileStore } from '../../stores/profileStore';
import { useAuthStore } from '../../stores/authStore';
import { createProfile } from '../../services/supabase/profile';
import { generateHandle } from '../../utils/anonymousHandle';
import { useUiStore } from '../../stores/uiStore';
import { haptic } from '../../utils/haptics';

export default function LocationPermissionScreen({
  navigation,
}: AuthScreenProps<'LocationPermission'>) {
  const [loading, setLoading] = useState(false);
  const { onboarding, setOnboardingLocation, setProfile } = useProfileStore();
  const { userId, phone, setOnboardingComplete } = useAuthStore();
  const { showToast } = useUiStore();

  async function finishOnboarding(locationGranted: boolean) {
    if (!userId || !onboarding.cityId) return;

    setLoading(true);
    setOnboardingLocation(locationGranted);

    const { handle, emoji } = generateHandle();
    const phoneHash = await sha256(phone ?? '');

    const { data, error } = await createProfile({
      userId,
      anonymousHandle: handle,
      handleEmoji: emoji,
      vibes: onboarding.vibes,
      interestTags: onboarding.interestTags,
      cityId: onboarding.cityId,
      phoneHash,
    });

    setLoading(false);

    if (error || !data) {
      showToast('Something went wrong. Please try again.', 'error');
      return;
    }

    haptic.success();
    setProfile(data);
    setOnboardingComplete(true);
    // RootNavigator will auto-redirect to MainStack
  }

  async function handleAllow() {
    const { status } = await Location.requestForegroundPermissionsAsync();
    await finishOnboarding(status === 'granted');
  }

  function handleSkip() {
    finishOnboarding(false);
  }

  return (
    <SafeAreaWrapper>
      <View style={styles.container}>
        <View style={styles.header}>
          <Text style={styles.step}>4 of 4</Text>
          <Text style={styles.title}>almost there 🎉</Text>
        </View>

        <View style={styles.card}>
          <Text style={styles.cardEmoji}>📍</Text>
          <Text style={styles.cardTitle}>see what's near you</Text>
          <Text style={styles.cardBody}>
            We only use your location to show nearby hangouts — never shared with other users,
            never stored as precise coordinates.
          </Text>
        </View>

        <View style={styles.bullets}>
          {[
            '🔒 Your exact location is private',
            '📏 Others see approximate distance only',
            '🚫 Never shared with other users',
          ].map((item) => (
            <Text key={item} style={styles.bullet}>
              {item}
            </Text>
          ))}
        </View>

        <View style={styles.actions}>
          <Button
            label="Allow Location"
            onPress={handleAllow}
            loading={loading}
            fullWidth
            size="lg"
          />
          <Button
            label="Maybe later"
            onPress={handleSkip}
            disabled={loading}
            variant="ghost"
            fullWidth
            size="md"
          />
        </View>
      </View>
    </SafeAreaWrapper>
  );
}

async function sha256(message: string): Promise<string> {
  // React Native doesn't have SubtleCrypto — use a simple hash for dev
  // In production, use expo-crypto: Crypto.digestStringAsync(Crypto.CryptoDigestAlgorithm.SHA256, message)
  let hash = 0;
  for (let i = 0; i < message.length; i++) {
    hash = (Math.imul(31, hash) + message.charCodeAt(i)) | 0;
  }
  return Math.abs(hash).toString(16).padStart(8, '0');
}

const styles = StyleSheet.create({
  container: {
    flex: 1,
    padding: Spacing.xl,
    gap: Spacing.xxl,
    justifyContent: 'center',
  },
  header: { gap: Spacing.xs },
  step: {
    fontSize: Typography.sm,
    color: Colors.textMuted,
    fontWeight: Typography.medium,
    letterSpacing: 1,
    textTransform: 'uppercase',
  },
  title: {
    fontSize: Typography.xxl,
    fontWeight: Typography.extrabold,
    color: Colors.textPrimary,
    letterSpacing: -0.5,
  },
  card: {
    backgroundColor: Colors.surfaceElevated,
    borderRadius: Radius.xxl,
    padding: Spacing.xl,
    alignItems: 'center',
    gap: Spacing.md,
    borderWidth: 1,
    borderColor: Colors.surfaceBorder,
  },
  cardEmoji: { fontSize: 48 },
  cardTitle: {
    fontSize: Typography.lg,
    fontWeight: Typography.bold,
    color: Colors.textPrimary,
    textAlign: 'center',
  },
  cardBody: {
    fontSize: Typography.sm,
    color: Colors.textSecondary,
    textAlign: 'center',
    lineHeight: Typography.sm * Typography.relaxed,
  },
  bullets: { gap: Spacing.sm },
  bullet: {
    fontSize: Typography.sm,
    color: Colors.textSecondary,
    lineHeight: Typography.sm * Typography.relaxed,
  },
  actions: { gap: Spacing.sm },
});
