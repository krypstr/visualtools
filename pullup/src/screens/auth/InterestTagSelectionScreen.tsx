import React, { useState } from 'react';
import {
  View,
  Text,
  ScrollView,
  StyleSheet,
} from 'react-native';
import type { AuthScreenProps } from '../../types/navigation';
import { Colors, Typography, Spacing, Radius } from '../../constants/theme';
import Button from '../../components/ui/Button';
import Tag from '../../components/ui/Tag';
import SafeAreaWrapper from '../../components/shared/SafeAreaWrapper';
import { INTERESTS_BY_CATEGORY } from '../../constants/interests';
import { useProfileStore } from '../../stores/profileStore';
import { Limits } from '../../constants/limits';
import { haptic } from '../../utils/haptics';

export default function InterestTagSelectionScreen({
  navigation,
}: AuthScreenProps<'InterestTagSelection'>) {
  const { onboarding, setOnboardingInterests } = useProfileStore();
  const [selected, setSelected] = useState<string[]>(onboarding.interestTags);

  function toggleTag(id: string) {
    setSelected((prev) => {
      if (prev.includes(id)) {
        haptic.light();
        return prev.filter((t) => t !== id);
      }
      if (prev.length >= Limits.MAX_INTEREST_TAGS) {
        haptic.error();
        return prev;
      }
      haptic.selection();
      return [...prev, id];
    });
  }

  function handleContinue() {
    setOnboardingInterests(selected);
    navigation.navigate('VibeSetup');
  }

  const remaining = Limits.MIN_INTEREST_TAGS - selected.length;

  return (
    <SafeAreaWrapper>
      <View style={styles.headerContainer}>
        <Text style={styles.step}>2 of 4</Text>
        <Text style={styles.title}>what are you into?</Text>
        <Text style={styles.subtitle}>
          {remaining > 0
            ? `Pick at least ${remaining} more`
            : `${selected.length} selected — you're good`}
        </Text>
      </View>

      <ScrollView
        style={styles.scroll}
        contentContainerStyle={styles.scrollContent}
        showsVerticalScrollIndicator={false}
      >
        {INTERESTS_BY_CATEGORY.map((cat) => (
          <View key={cat.id} style={styles.category}>
            <Text style={styles.catLabel}>
              {cat.emoji} {cat.label}
            </Text>
            <View style={styles.tagRow}>
              {cat.tags.map((tag) => (
                <Tag
                  key={tag.id}
                  label={tag.label}
                  emoji={tag.emoji}
                  selected={selected.includes(tag.id)}
                  onPress={() => toggleTag(tag.id)}
                />
              ))}
            </View>
          </View>
        ))}
        <View style={styles.bottomPad} />
      </ScrollView>

      <View style={styles.footer}>
        <Button
          label={`Continue (${selected.length} selected)`}
          onPress={handleContinue}
          disabled={selected.length < Limits.MIN_INTEREST_TAGS}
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
    fontSize: Typography.sm,
    color: Colors.textSecondary,
  },
  scroll: { flex: 1 },
  scrollContent: {
    paddingHorizontal: Spacing.xl,
    paddingTop: Spacing.lg,
    gap: Spacing.xl,
  },
  category: { gap: Spacing.md },
  catLabel: {
    fontSize: Typography.sm,
    fontWeight: Typography.semibold,
    color: Colors.textSecondary,
    letterSpacing: 0.5,
    textTransform: 'uppercase',
  },
  tagRow: {
    flexDirection: 'row',
    flexWrap: 'wrap',
    gap: Spacing.sm,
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
