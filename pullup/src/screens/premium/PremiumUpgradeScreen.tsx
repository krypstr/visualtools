import React from 'react';
import { View, Text, StyleSheet, TouchableOpacity } from 'react-native';
import { Colors, Typography, Spacing } from '../../constants/theme';
import SafeAreaWrapper from '../../components/shared/SafeAreaWrapper';

export default function PremiumUpgradeScreen({ navigation }: any) {
  return (
    <SafeAreaWrapper>
      <View style={styles.container}>
        <TouchableOpacity onPress={() => navigation.goBack()}>
          <Text style={styles.back}>← Back</Text>
        </TouchableOpacity>
        <Text style={styles.emoji}>🚀</Text>
        <Text style={styles.title}>PremiumUpgradeScreen</Text>
        <Text style={styles.sub}>Coming soon — planned in the blueprint</Text>
      </View>
    </SafeAreaWrapper>
  );
}

const styles = StyleSheet.create({
  container: { flex: 1, padding: Spacing.xl, gap: Spacing.lg, justifyContent: 'center', alignItems: 'center' },
  back: { color: Colors.primary, fontSize: Typography.base, alignSelf: 'flex-start' },
  emoji: { fontSize: 56 },
  title: { fontSize: Typography.xxl, fontWeight: '800', color: Colors.textPrimary, textAlign: 'center' },
  sub: { fontSize: Typography.base, color: Colors.textMuted, textAlign: 'center' },
});
