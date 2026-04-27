import React, { useEffect } from 'react';
import { View, Text, StyleSheet } from 'react-native';
import type { AuthScreenProps } from '../../types/navigation';
import { Colors, Typography, Spacing } from '../../constants/theme';
import { useAuthStore } from '../../stores/authStore';

export default function SplashScreen({ navigation }: AuthScreenProps<'Splash'>) {
  const { isAuthenticated, onboardingComplete } = useAuthStore();

  useEffect(() => {
    const timer = setTimeout(() => {
      if (isAuthenticated && !onboardingComplete) {
        navigation.replace('CitySelection');
      } else {
        navigation.replace('PhoneEntry');
      }
    }, 1800);

    return () => clearTimeout(timer);
  }, [isAuthenticated, onboardingComplete, navigation]);

  return (
    <View style={styles.container}>
      <Text style={styles.logo}>pullup</Text>
      <Text style={styles.tagline}>show up. connect. vibe.</Text>
    </View>
  );
}

const styles = StyleSheet.create({
  container: {
    flex: 1,
    backgroundColor: Colors.background,
    alignItems: 'center',
    justifyContent: 'center',
    gap: Spacing.md,
  },
  logo: {
    fontSize: Typography.display,
    fontWeight: Typography.extrabold,
    color: Colors.primary,
    letterSpacing: -2,
  },
  tagline: {
    fontSize: Typography.base,
    color: Colors.textMuted,
    letterSpacing: 1,
  },
});
