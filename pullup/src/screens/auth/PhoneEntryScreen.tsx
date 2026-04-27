import React, { useState } from 'react';
import {
  View,
  Text,
  TextInput,
  StyleSheet,
  KeyboardAvoidingView,
  Platform,
  ScrollView,
} from 'react-native';
import type { AuthScreenProps } from '../../types/navigation';
import { Colors, Typography, Spacing, Radius } from '../../constants/theme';
import Button from '../../components/ui/Button';
import SafeAreaWrapper from '../../components/shared/SafeAreaWrapper';
import { requestOTP } from '../../services/supabase/auth';
import { useProfileStore } from '../../stores/profileStore';
import { useUiStore } from '../../stores/uiStore';
import { phoneSchema } from '../../utils/validation';

export default function PhoneEntryScreen({ navigation }: AuthScreenProps<'PhoneEntry'>) {
  const [phone, setPhone] = useState('');
  const [loading, setLoading] = useState(false);
  const { setOnboardingPhone } = useProfileStore();
  const { showToast } = useUiStore();

  const formattedPhone = `+91${phone}`;

  async function handleContinue() {
    const result = phoneSchema.safeParse(phone);
    if (!result.success) {
      showToast(result.error.errors[0]?.message ?? 'Invalid number', 'error');
      return;
    }

    setLoading(true);
    const { error } = await requestOTP(formattedPhone);
    setLoading(false);

    if (error) {
      showToast('Failed to send OTP. Try again.', 'error');
      return;
    }

    setOnboardingPhone(formattedPhone);
    navigation.navigate('OTPVerification', { phone: formattedPhone });
  }

  return (
    <SafeAreaWrapper>
      <KeyboardAvoidingView
        style={styles.flex}
        behavior={Platform.OS === 'ios' ? 'padding' : undefined}
      >
        <ScrollView
          contentContainerStyle={styles.scroll}
          keyboardShouldPersistTaps="handled"
        >
          <View style={styles.header}>
            <Text style={styles.title}>what's your number?</Text>
            <Text style={styles.subtitle}>
              We'll send you a one-time code.{'\n'}No passwords, no BS.
            </Text>
          </View>

          <View style={styles.inputRow}>
            <View style={styles.prefix}>
              <Text style={styles.prefixText}>🇮🇳 +91</Text>
            </View>
            <TextInput
              style={styles.input}
              value={phone}
              onChangeText={(t) => setPhone(t.replace(/\D/g, '').slice(0, 10))}
              keyboardType="number-pad"
              placeholder="98765 43210"
              placeholderTextColor={Colors.textMuted}
              maxLength={10}
              autoFocus
            />
          </View>

          <Button
            label="Send OTP"
            onPress={handleContinue}
            loading={loading}
            disabled={phone.length !== 10}
            fullWidth
            size="lg"
            style={styles.cta}
          />

          <Text style={styles.disclaimer}>
            By continuing, you confirm you are 18 or older and agree to our Terms & Privacy Policy.
          </Text>
        </ScrollView>
      </KeyboardAvoidingView>
    </SafeAreaWrapper>
  );
}

const styles = StyleSheet.create({
  flex: { flex: 1 },
  scroll: {
    flexGrow: 1,
    padding: Spacing.xl,
    justifyContent: 'center',
    gap: Spacing.xl,
  },
  header: { gap: Spacing.sm },
  title: {
    fontSize: Typography.xxl,
    fontWeight: Typography.extrabold,
    color: Colors.textPrimary,
    letterSpacing: -0.5,
  },
  subtitle: {
    fontSize: Typography.base,
    color: Colors.textSecondary,
    lineHeight: Typography.base * Typography.normal,
  },
  inputRow: {
    flexDirection: 'row',
    alignItems: 'center',
    backgroundColor: Colors.surfaceElevated,
    borderRadius: Radius.xl,
    borderWidth: 1,
    borderColor: Colors.surfaceBorder,
    overflow: 'hidden',
  },
  prefix: {
    paddingHorizontal: Spacing.lg,
    paddingVertical: Spacing.lg,
    borderRightWidth: 1,
    borderRightColor: Colors.surfaceBorder,
  },
  prefixText: {
    fontSize: Typography.base,
    color: Colors.textPrimary,
    fontWeight: Typography.medium,
  },
  input: {
    flex: 1,
    paddingHorizontal: Spacing.lg,
    paddingVertical: Spacing.lg,
    fontSize: Typography.lg,
    color: Colors.textPrimary,
    fontWeight: Typography.medium,
    letterSpacing: 2,
  },
  cta: { marginTop: Spacing.sm },
  disclaimer: {
    fontSize: Typography.xs,
    color: Colors.textMuted,
    textAlign: 'center',
    lineHeight: Typography.xs * Typography.relaxed,
  },
});
