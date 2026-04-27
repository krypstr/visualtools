import React from 'react';
import { View, Text, StyleSheet, ScrollView, TouchableOpacity } from 'react-native';
import type { MainScreenProps } from '../../types/navigation';
import { Colors, Typography, Spacing, Radius } from '../../constants/theme';
import SafeAreaWrapper from '../../components/shared/SafeAreaWrapper';
import Button from '../../components/ui/Button';

export default function HangoutDetailScreen({ navigation, route }: MainScreenProps<'HangoutDetail'>) {
  return (
    <SafeAreaWrapper>
      <View style={styles.header}>
        <TouchableOpacity onPress={() => navigation.goBack()}>
          <Text style={styles.back}>✕</Text>
        </TouchableOpacity>
        <Text style={styles.title}>Hangout</Text>
        <View style={{ width: 32 }} />
      </View>
      <ScrollView contentContainerStyle={styles.content}>
        <View style={styles.placeholder}>
          <Text style={styles.placeholderEmoji}>📍</Text>
          <Text style={styles.placeholderText}>Hangout detail coming in Month 2</Text>
        </View>
      </ScrollView>
      <View style={styles.footer}>
        <Button label="Join Anonymously" onPress={() => navigation.navigate('JoinConfirmed', { hangoutId: route.params.hangoutId, chatId: 'mock' })} fullWidth size="lg" />
      </View>
    </SafeAreaWrapper>
  );
}

const styles = StyleSheet.create({
  header: { flexDirection: 'row', alignItems: 'center', justifyContent: 'space-between', padding: Spacing.xl, borderBottomWidth: 1, borderBottomColor: Colors.surfaceBorder },
  back: { fontSize: Typography.xl, color: Colors.textSecondary },
  title: { fontSize: Typography.md, fontWeight: Typography.bold, color: Colors.textPrimary },
  content: { padding: Spacing.xl },
  placeholder: { alignItems: 'center', paddingTop: 80, gap: Spacing.md },
  placeholderEmoji: { fontSize: 56 },
  placeholderText: { fontSize: Typography.base, color: Colors.textMuted, textAlign: 'center' },
  footer: { padding: Spacing.xl, borderTopWidth: 1, borderTopColor: Colors.surfaceBorder },
});
