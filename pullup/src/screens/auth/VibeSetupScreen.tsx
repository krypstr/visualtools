import React, { useState } from 'react';
import { View, Text, ScrollView, StyleSheet } from 'react-native';
import type { AuthScreenProps } from '../../types/navigation';
import { Colors, Typography, Spacing } from '../../constants/theme';
import Button from '../../components/ui/Button';
import VibeCard from '../../components/ui/VibeCard';
import SafeAreaWrapper from '../../components/shared/SafeAreaWrapper';
import { VIBES } from '../../constants/vibes';
import { useProfileStore } from '../../stores/profileStore';
import type { VibeId } from '../../types/models';
import { haptic } from '../../utils/haptics';

export default function VibeSetupScreen({ navigation }: AuthScreenProps<'VibeSetup'>) {
  const { onboarding, setOnboardingVibes } = useProfileStore();
  const [selected, setSelected] = useState<VibeId>(
    onboarding.vibes[0] ?? ('' as VibeId),
  );

  function selectVibe(id: VibeId) {
    haptic.selection();
    setSelected(id);
  }

  function handleContinue() {
    setOnboardingVibes([selected]);
    navigation.navigate('LocationPermission');
  }

  return (
    <SafeAreaWrapper>
      <View style={styles.headerContainer}>
        <Text style={styles.step}>3 of 4</Text>
        <Text style={styles.title}>what's your vibe?</Text>
        <Text style={styles.subtitle}>Pick the one that feels most you.</Text>
      </View>

      <ScrollView
        style={styles.scroll}
        contentContainerStyle={styles.scrollContent}
        showsVerticalScrollIndicator={false}
      >
        <View style={styles.grid}>
          {VIBES.map((vibe) => (
            <VibeCard
              key={vibe.id}
              vibe={vibe}
              selected={selected === vibe.id}
              onPress={() => selectVibe(vibe.id)}
            />
          ))}
        </View>
        <View style={styles.bottomPad} />
      </ScrollView>

      <View style={styles.footer}>
        <Button
          label="Continue"
          onPress={handleContinue}
          disabled={!selected}
          fullWidth
          size="lg"
        />
      </View>
    </SafeAreaWrapper>
  );
}

const styles = StyleSheet.create({
  headerContainer: {
    padding: Spacing.xl,
    paddingBottom: Spacing.md,
    gap: Spacing.xs,
  },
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
  subtitle: {
    fontSize: Typography.base,
    color: Colors.textSecondary,
  },
  scroll: { flex: 1 },
  scrollContent: {
    paddingHorizontal: Spacing.xl,
    paddingTop: Spacing.lg,
  },
  grid: {
    flexDirection: 'row',
    flexWrap: 'wrap',
    gap: Spacing.md,
  },
  bottomPad: { height: Spacing.xxl },
  footer: {
    padding: Spacing.xl,
    paddingTop: Spacing.md,
    borderTopWidth: 1,
    borderTopColor: Colors.surfaceBorder,
    backgroundColor: Colors.background,
  },
});
