import React, { useState } from 'react';
import {
  View,
  Text,
  StyleSheet,
  TouchableOpacity,
  ActivityIndicator,
} from 'react-native';
import { FlashList } from '@shopify/flash-list';
import type { TabScreenProps } from '../../types/navigation';
import { Colors, Typography, Spacing, Radius } from '../../constants/theme';
import SafeAreaWrapper from '../../components/shared/SafeAreaWrapper';
import { useFeedStore } from '../../stores/feedStore';
import type { HangoutCard } from '../../types/models';
import { formatHangoutTime } from '../../utils/dateHelpers';
import { VIBE_MAP } from '../../constants/vibes';
import { INTEREST_MAP } from '../../constants/interests';
import ProgressBar from '../../components/ui/ProgressBar';
import AnonAvatar from '../../components/ui/AnonAvatar';

export default function HomeScreen({ navigation }: TabScreenProps<'Feed'>) {
  const { hangouts, mode, isLoading, setMode } = useFeedStore();
  const [parentNav] = useState(() => (navigation as any).getParent());

  function openCreateHangout() {
    (navigation as any).getParent()?.navigate('CreateHangout');
  }

  function openHangout(id: string) {
    (navigation as any).getParent()?.navigate('HangoutDetail', { hangoutId: id });
  }

  function renderCard({ item }: { item: HangoutCard }) {
    const vibe = item.vibes[0] ? VIBE_MAP[item.vibes[0]] : null;
    const interest = INTEREST_MAP[item.interestTag];

    return (
      <TouchableOpacity
        style={[styles.card, vibe && { borderLeftColor: vibe.color }]}
        onPress={() => openHangout(item.id)}
        activeOpacity={0.85}
      >
        <View style={styles.cardTop}>
          <View style={styles.cardMeta}>
            <Text style={styles.locationName}>{item.location.shortName}</Text>
            <Text style={styles.hangoutTime}>{formatHangoutTime(item.hangoutTime)}</Text>
          </View>
          {vibe && (
            <View style={[styles.vibeBadge, { backgroundColor: `${vibe.color}22` }]}>
              <Text style={[styles.vibeBadgeText, { color: vibe.color }]}>
                {vibe.emoji} {vibe.label}
              </Text>
            </View>
          )}
        </View>

        <Text style={styles.description} numberOfLines={2}>
          {item.description}
        </Text>

        <View style={styles.cardBottom}>
          <AnonAvatar
            handle={item.creatorPublicProfile.anonymousHandle}
            emoji={item.creatorPublicProfile.handleEmoji}
            vibes={item.creatorPublicProfile.vibes}
            size="sm"
            showHandle
          />
          {interest && (
            <View style={styles.interestBadge}>
              <Text style={styles.interestText}>
                {interest.emoji} {interest.label}
              </Text>
            </View>
          )}
          <ProgressBar
            current={item.currentCapacity}
            max={item.maxCapacity}
            showLabel
          />
        </View>

        {item.sharedInterests.length > 0 && (
          <View style={styles.sharedRow}>
            <Text style={styles.sharedText}>
              ✨ {item.sharedInterests.length} shared interest
              {item.sharedInterests.length > 1 ? 's' : ''}
            </Text>
          </View>
        )}
      </TouchableOpacity>
    );
  }

  return (
    <SafeAreaWrapper>
      {/* Header */}
      <View style={styles.header}>
        <Text style={styles.wordmark}>pullup</Text>
        <View style={styles.modeToggle}>
          <TouchableOpacity
            style={[styles.toggleBtn, mode === 'city' && styles.toggleActive]}
            onPress={() => setMode('city')}
          >
            <Text style={[styles.toggleText, mode === 'city' && styles.toggleTextActive]}>
              City
            </Text>
          </TouchableOpacity>
          <TouchableOpacity
            style={[styles.toggleBtn, mode === 'nearby' && styles.toggleActive]}
            onPress={() => setMode('nearby')}
          >
            <Text style={[styles.toggleText, mode === 'nearby' && styles.toggleTextActive]}>
              Nearby
            </Text>
          </TouchableOpacity>
        </View>
      </View>

      {/* Feed */}
      {isLoading && hangouts.length === 0 ? (
        <View style={styles.center}>
          <ActivityIndicator color={Colors.primary} size="large" />
        </View>
      ) : (
        <FlashList
          data={hangouts}
          renderItem={renderCard}
          estimatedItemSize={180}
          contentContainerStyle={styles.listContent}
          ListEmptyComponent={
            <View style={styles.empty}>
              <Text style={styles.emptyEmoji}>🏙️</Text>
              <Text style={styles.emptyTitle}>No pullups yet</Text>
              <Text style={styles.emptySubtitle}>
                Be the first to post one in your city.
              </Text>
            </View>
          }
          keyExtractor={(item) => item.id}
        />
      )}

      {/* FAB */}
      <TouchableOpacity style={styles.fab} onPress={openCreateHangout} activeOpacity={0.85}>
        <Text style={styles.fabText}>+ Pullup</Text>
      </TouchableOpacity>
    </SafeAreaWrapper>
  );
}

const styles = StyleSheet.create({
  header: {
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'space-between',
    paddingHorizontal: Spacing.xl,
    paddingVertical: Spacing.md,
    borderBottomWidth: 1,
    borderBottomColor: Colors.surfaceBorder,
  },
  wordmark: {
    fontSize: Typography.xl,
    fontWeight: Typography.extrabold,
    color: Colors.primary,
    letterSpacing: -1,
  },
  modeToggle: {
    flexDirection: 'row',
    backgroundColor: Colors.surfaceElevated,
    borderRadius: Radius.full,
    padding: 3,
  },
  toggleBtn: {
    paddingHorizontal: Spacing.md,
    paddingVertical: Spacing.xs,
    borderRadius: Radius.full,
  },
  toggleActive: {
    backgroundColor: Colors.primary,
  },
  toggleText: {
    fontSize: Typography.sm,
    fontWeight: Typography.medium,
    color: Colors.textMuted,
  },
  toggleTextActive: {
    color: '#fff',
  },
  listContent: {
    padding: Spacing.xl,
  },
  card: {
    backgroundColor: Colors.surfaceElevated,
    borderRadius: Radius.xl,
    borderWidth: 1,
    borderColor: Colors.surfaceBorder,
    borderLeftWidth: 3,
    borderLeftColor: Colors.primary,
    padding: Spacing.lg,
    gap: Spacing.md,
    marginBottom: Spacing.md,
  },
  cardTop: {
    flexDirection: 'row',
    justifyContent: 'space-between',
    alignItems: 'flex-start',
  },
  cardMeta: { gap: 2 },
  locationName: {
    fontSize: Typography.md,
    fontWeight: Typography.bold,
    color: Colors.textPrimary,
  },
  hangoutTime: {
    fontSize: Typography.sm,
    color: Colors.primary,
    fontWeight: Typography.medium,
  },
  vibeBadge: {
    paddingHorizontal: Spacing.sm,
    paddingVertical: 3,
    borderRadius: Radius.full,
  },
  vibeBadgeText: {
    fontSize: Typography.xs,
    fontWeight: Typography.semibold,
  },
  description: {
    fontSize: Typography.base,
    color: Colors.textSecondary,
    lineHeight: Typography.base * Typography.normal,
  },
  cardBottom: {
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'space-between',
    gap: Spacing.sm,
  },
  interestBadge: {
    backgroundColor: Colors.surface,
    borderRadius: Radius.full,
    paddingHorizontal: Spacing.sm,
    paddingVertical: 3,
  },
  interestText: {
    fontSize: Typography.xs,
    color: Colors.textSecondary,
  },
  sharedRow: {
    borderTopWidth: 1,
    borderTopColor: Colors.surfaceBorder,
    paddingTop: Spacing.sm,
  },
  sharedText: {
    fontSize: Typography.xs,
    color: Colors.accentAlt,
    fontWeight: Typography.medium,
  },
  center: {
    flex: 1,
    alignItems: 'center',
    justifyContent: 'center',
  },
  empty: {
    flex: 1,
    alignItems: 'center',
    justifyContent: 'center',
    paddingTop: 80,
    gap: Spacing.md,
  },
  emptyEmoji: { fontSize: 56 },
  emptyTitle: {
    fontSize: Typography.lg,
    fontWeight: Typography.bold,
    color: Colors.textPrimary,
  },
  emptySubtitle: {
    fontSize: Typography.base,
    color: Colors.textMuted,
    textAlign: 'center',
  },
  fab: {
    position: 'absolute',
    bottom: Spacing.xxl,
    alignSelf: 'center',
    backgroundColor: Colors.primary,
    borderRadius: Radius.full,
    paddingHorizontal: Spacing.xl,
    paddingVertical: Spacing.md,
    shadowColor: Colors.primary,
    shadowOffset: { width: 0, height: 4 },
    shadowOpacity: 0.4,
    shadowRadius: 12,
    elevation: 8,
  },
  fabText: {
    color: '#fff',
    fontWeight: Typography.bold,
    fontSize: Typography.base,
  },
});
