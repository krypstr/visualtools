import React from 'react';
import {
  View,
  Text,
  StyleSheet,
  ScrollView,
  TouchableOpacity,
} from 'react-native';
import type { TabScreenProps } from '../../types/navigation';
import { Colors, Typography, Spacing, Radius } from '../../constants/theme';
import SafeAreaWrapper from '../../components/shared/SafeAreaWrapper';
import AnonAvatar from '../../components/ui/AnonAvatar';
import Tag from '../../components/ui/Tag';
import Button from '../../components/ui/Button';
import { useProfileStore } from '../../stores/profileStore';
import { VIBE_MAP } from '../../constants/vibes';
import { INTEREST_MAP } from '../../constants/interests';

export default function ProfileScreen({ navigation }: TabScreenProps<'Profile'>) {
  const { profile } = useProfileStore();
  const nav = (navigation as any).getParent();

  if (!profile) return null;

  return (
    <SafeAreaWrapper>
      <ScrollView contentContainerStyle={styles.scroll}>
        {/* Header */}
        <View style={styles.header}>
          <Text style={styles.wordmark}>you</Text>
          <TouchableOpacity onPress={() => nav?.navigate('Settings')}>
            <Text style={styles.settingsIcon}>⚙️</Text>
          </TouchableOpacity>
        </View>

        {/* Profile card */}
        <View style={styles.profileCard}>
          <AnonAvatar
            handle={profile.anonymousHandle}
            emoji={profile.handleEmoji}
            vibes={profile.vibes}
            size="lg"
            showHandle
          />

          {/* Vibes */}
          <View style={styles.vibesRow}>
            {profile.vibes.map((vibeId) => {
              const vibe = VIBE_MAP[vibeId];
              return vibe ? (
                <View
                  key={vibeId}
                  style={[styles.vibePill, { backgroundColor: `${vibe.color}22` }]}
                >
                  <Text style={[styles.vibePillText, { color: vibe.color }]}>
                    {vibe.emoji} {vibe.label}
                  </Text>
                </View>
              ) : null;
            })}
          </View>

          {profile.subscription === 'premium' && (
            <View style={styles.premiumBadge}>
              <Text style={styles.premiumText}>✨ Pullup+</Text>
            </View>
          )}
        </View>

        {/* Interests */}
        <View style={styles.section}>
          <Text style={styles.sectionTitle}>Interests</Text>
          <View style={styles.tagWrap}>
            {profile.interestTags.map((id) => {
              const tag = INTEREST_MAP[id];
              return tag ? (
                <Tag key={id} label={tag.label} emoji={tag.emoji} selected />
              ) : null;
            })}
          </View>
        </View>

        {/* Actions */}
        <View style={styles.actions}>
          <Button
            label="Edit Profile"
            onPress={() => nav?.navigate('EditProfile')}
            variant="secondary"
            fullWidth
          />
          <Button
            label="My Hangouts"
            onPress={() => nav?.navigate('MyHangouts')}
            variant="secondary"
            fullWidth
          />
          {profile.subscription === 'free' && (
            <Button
              label="✨ Go Premium"
              onPress={() => nav?.navigate('PremiumUpgrade', { source: 'profile' })}
              fullWidth
            />
          )}
        </View>
      </ScrollView>
    </SafeAreaWrapper>
  );
}

const styles = StyleSheet.create({
  scroll: { padding: Spacing.xl, gap: Spacing.xl },
  header: {
    flexDirection: 'row',
    justifyContent: 'space-between',
    alignItems: 'center',
  },
  wordmark: {
    fontSize: Typography.xl,
    fontWeight: Typography.extrabold,
    color: Colors.textPrimary,
    letterSpacing: -0.5,
  },
  settingsIcon: { fontSize: 22 },
  profileCard: {
    backgroundColor: Colors.surfaceElevated,
    borderRadius: Radius.xxl,
    padding: Spacing.xxl,
    alignItems: 'center',
    gap: Spacing.lg,
    borderWidth: 1,
    borderColor: Colors.surfaceBorder,
  },
  vibesRow: {
    flexDirection: 'row',
    gap: Spacing.sm,
    flexWrap: 'wrap',
    justifyContent: 'center',
  },
  vibePill: {
    paddingHorizontal: Spacing.md,
    paddingVertical: Spacing.xs,
    borderRadius: Radius.full,
  },
  vibePillText: {
    fontSize: Typography.sm,
    fontWeight: Typography.semibold,
  },
  premiumBadge: {
    backgroundColor: `${Colors.primary}22`,
    borderRadius: Radius.full,
    paddingHorizontal: Spacing.md,
    paddingVertical: Spacing.xs,
  },
  premiumText: {
    fontSize: Typography.sm,
    color: Colors.primary,
    fontWeight: Typography.semibold,
  },
  section: { gap: Spacing.md },
  sectionTitle: {
    fontSize: Typography.sm,
    fontWeight: Typography.semibold,
    color: Colors.textMuted,
    textTransform: 'uppercase',
    letterSpacing: 1,
  },
  tagWrap: {
    flexDirection: 'row',
    flexWrap: 'wrap',
    gap: Spacing.sm,
  },
  actions: { gap: Spacing.sm },
});
