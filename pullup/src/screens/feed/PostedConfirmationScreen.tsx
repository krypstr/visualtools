import React from 'react';
import { View, Text, StyleSheet, TouchableOpacity } from 'react-native';
import { Colors, Typography, Spacing } from '../../constants/theme';
import SafeAreaWrapper from '../../components/shared/SafeAreaWrapper';

export default function PostedConfirmationScreen({ navigation }: any) {
  return (
    <SafeAreaWrapper>
      <View style={styles.container}>
        <TouchableOpacity onPress={() => navigation.goBack()}><Text style={styles.back}>✕ Close</Text></TouchableOpacity>
        <Text style={styles.title}>PostedConfirmation</Text>
        <Text style={styles.sub}>Coming in Month 2 🚀</Text>
      </View>
    </SafeAreaWrapper>
  );
}

const styles = StyleSheet.create({
  container: { flex: 1, padding: Spacing.xl, gap: Spacing.xl, justifyContent: 'center', alignItems: 'center' },
  back: { color: Colors.primary, fontSize: Typography.base },
  title: { fontSize: Typography.xxl, fontWeight: '800', color: Colors.textPrimary },
  sub: { fontSize: Typography.base, color: Colors.textMuted },
});
