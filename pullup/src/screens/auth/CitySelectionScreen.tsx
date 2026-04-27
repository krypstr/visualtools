import React from 'react';
import { View, Text, TouchableOpacity, StyleSheet } from 'react-native';
import type { AuthScreenProps } from '../../types/navigation';
import { Colors, Typography, Spacing, Radius } from '../../constants/theme';
import Button from '../../components/ui/Button';
import SafeAreaWrapper from '../../components/shared/SafeAreaWrapper';
import { CITY_LIST } from '../../constants/cities';
import { useProfileStore } from '../../stores/profileStore';
import type { CityId } from '../../types/models';

const CITY_EMOJIS: Record<CityId, string> = {
  mumbai: '🌊',
  delhi_ncr: '🏙️',
};

const CITY_TAGLINES: Record<CityId, string> = {
  mumbai: 'City that never sleeps',
  delhi_ncr: 'Dilli ki dil walon ki baat',
};

export default function CitySelectionScreen({ navigation }: AuthScreenProps<'CitySelection'>) {
  const { onboarding, setOnboardingCity } = useProfileStore();
  const selected = onboarding.cityId;

  return (
    <SafeAreaWrapper>
      <View style={styles.container}>
        <View style={styles.header}>
          <Text style={styles.step}>1 of 4</Text>
          <Text style={styles.title}>where are you?</Text>
          <Text style={styles.subtitle}>We're live in two cities right now.</Text>
        </View>

        <View style={styles.cities}>
          {CITY_LIST.map((city) => (
            <TouchableOpacity
              key={city.id}
              onPress={() => setOnboardingCity(city.id as CityId)}
              activeOpacity={0.8}
              style={[
                styles.cityCard,
                selected === city.id && styles.cityCardSelected,
              ]}
            >
              <Text style={styles.cityEmoji}>{CITY_EMOJIS[city.id as CityId]}</Text>
              <Text style={[styles.cityName, selected === city.id && styles.cityNameSelected]}>
                {city.displayName}
              </Text>
              <Text style={styles.cityTagline}>{CITY_TAGLINES[city.id as CityId]}</Text>
              {selected === city.id && (
                <View style={styles.selectedBadge}>
                  <Text style={styles.selectedBadgeText}>✓</Text>
                </View>
              )}
            </TouchableOpacity>
          ))}
        </View>

        <Button
          label="Continue"
          onPress={() => navigation.navigate('InterestTagSelection')}
          disabled={!selected}
          fullWidth
          size="lg"
        />
      </View>
    </SafeAreaWrapper>
  );
}

const styles = StyleSheet.create({
  container: {
    flex: 1,
    padding: Spacing.xl,
    gap: Spacing.xxl,
    justifyContent: 'center',
  },
  header: { gap: Spacing.sm },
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
  cities: {
    flexDirection: 'row',
    gap: Spacing.lg,
  },
  cityCard: {
    flex: 1,
    backgroundColor: Colors.surfaceElevated,
    borderRadius: Radius.xxl,
    borderWidth: 1.5,
    borderColor: Colors.surfaceBorder,
    padding: Spacing.xl,
    alignItems: 'center',
    gap: Spacing.sm,
  },
  cityCardSelected: {
    borderColor: Colors.primary,
    backgroundColor: `${Colors.primary}12`,
  },
  cityEmoji: {
    fontSize: 40,
  },
  cityName: {
    fontSize: Typography.md,
    fontWeight: Typography.bold,
    color: Colors.textPrimary,
    textAlign: 'center',
  },
  cityNameSelected: {
    color: Colors.primary,
  },
  cityTagline: {
    fontSize: Typography.xs,
    color: Colors.textMuted,
    textAlign: 'center',
  },
  selectedBadge: {
    position: 'absolute',
    top: Spacing.md,
    right: Spacing.md,
    width: 24,
    height: 24,
    borderRadius: Radius.full,
    backgroundColor: Colors.primary,
    alignItems: 'center',
    justifyContent: 'center',
  },
  selectedBadgeText: {
    color: '#fff',
    fontSize: Typography.sm,
    fontWeight: Typography.bold,
  },
});
