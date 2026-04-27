import React, { useState, useRef, useEffect } from 'react';
import {
  View,
  Text,
  TextInput,
  StyleSheet,
  KeyboardAvoidingView,
  Platform,
  TouchableOpacity,
} from 'react-native';
import type { AuthScreenProps } from '../../types/navigation';
import { Colors, Typography, Spacing, Radius } from '../../constants/theme';
import Button from '../../components/ui/Button';
import SafeAreaWrapper from '../../components/shared/SafeAreaWrapper';
import { verifyOTP, requestOTP } from '../../services/supabase/auth';
import { useAuthStore } from '../../stores/authStore';
import { useUiStore } from '../../stores/uiStore';
import { Limits } from '../../constants/limits';

const OTP_LENGTH = 6;

export default function OTPVerificationScreen({
  navigation,
  route,
}: AuthScreenProps<'OTPVerification'>) {
  const { phone } = route.params;
  const [otp, setOtp] = useState('');
  const [loading, setLoading] = useState(false);
  const [resendCooldown, setResendCooldown] = useState(Limits.OTP_RESEND_COOLDOWN_SECONDS);
  const inputRef = useRef<TextInput>(null);
  const { setSession } = useAuthStore();
  const { showToast } = useUiStore();

  useEffect(() => {
    if (resendCooldown <= 0) return;
    const interval = setInterval(() => {
      setResendCooldown((s) => Math.max(0, s - 1));
    }, 1000);
    return () => clearInterval(interval);
  }, [resendCooldown]);

  useEffect(() => {
    if (otp.length === OTP_LENGTH) {
      handleVerify();
    }
  }, [otp]);

  async function handleVerify() {
    if (otp.length !== OTP_LENGTH) return;
    setLoading(true);
    const { data, error } = await verifyOTP(phone, otp);
    setLoading(false);

    if (error || !data) {
      showToast('Wrong code. Try again.', 'error');
      setOtp('');
      return;
    }

    setSession({ ...data, phone });
    navigation.replace('CitySelection');
  }

  async function handleResend() {
    if (resendCooldown > 0) return;
    const { error } = await requestOTP(phone);
    if (error) {
      showToast('Could not resend. Try again later.', 'error');
      return;
    }
    showToast('New code sent!', 'success');
    setResendCooldown(Limits.OTP_RESEND_COOLDOWN_SECONDS);
    setOtp('');
  }

  const displayPhone = phone.replace('+91', '');
  const chunks = otp.padEnd(OTP_LENGTH, ' ').split('');

  return (
    <SafeAreaWrapper>
      <KeyboardAvoidingView
        style={styles.flex}
        behavior={Platform.OS === 'ios' ? 'padding' : undefined}
      >
        <View style={styles.container}>
          <TouchableOpacity onPress={() => navigation.goBack()} style={styles.back}>
            <Text style={styles.backText}>← Back</Text>
          </TouchableOpacity>

          <View style={styles.header}>
            <Text style={styles.title}>enter the code</Text>
            <Text style={styles.subtitle}>
              Sent to +91 {displayPhone}
            </Text>
          </View>

          {/* Hidden real input */}
          <TextInput
            ref={inputRef}
            value={otp}
            onChangeText={(t) => setOtp(t.replace(/\D/g, '').slice(0, OTP_LENGTH))}
            keyboardType="number-pad"
            maxLength={OTP_LENGTH}
            autoFocus
            style={styles.hiddenInput}
            caretHidden
          />

          {/* Visual OTP boxes */}
          <TouchableOpacity
            style={styles.otpRow}
            onPress={() => inputRef.current?.focus()}
            activeOpacity={1}
          >
            {chunks.map((char, i) => (
              <View
                key={i}
                style={[
                  styles.otpBox,
                  i === otp.length && styles.otpBoxActive,
                  otp.length > i && styles.otpBoxFilled,
                ]}
              >
                <Text style={styles.otpChar}>{char.trim()}</Text>
              </View>
            ))}
          </TouchableOpacity>

          <Button
            label="Verify"
            onPress={handleVerify}
            loading={loading}
            disabled={otp.length !== OTP_LENGTH}
            fullWidth
            size="lg"
            style={styles.cta}
          />

          <TouchableOpacity onPress={handleResend} disabled={resendCooldown > 0}>
            <Text style={[styles.resend, resendCooldown > 0 && styles.resendDisabled]}>
              {resendCooldown > 0 ? `Resend in ${resendCooldown}s` : 'Resend code'}
            </Text>
          </TouchableOpacity>
        </View>
      </KeyboardAvoidingView>
    </SafeAreaWrapper>
  );
}

const styles = StyleSheet.create({
  flex: { flex: 1 },
  container: {
    flex: 1,
    padding: Spacing.xl,
    gap: Spacing.xl,
    justifyContent: 'center',
  },
  back: { alignSelf: 'flex-start' },
  backText: { color: Colors.primary, fontSize: Typography.base, fontWeight: Typography.medium },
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
  },
  hiddenInput: {
    position: 'absolute',
    opacity: 0,
    height: 0,
  },
  otpRow: {
    flexDirection: 'row',
    gap: Spacing.sm,
    justifyContent: 'center',
  },
  otpBox: {
    width: 48,
    height: 56,
    borderRadius: Radius.md,
    borderWidth: 1.5,
    borderColor: Colors.surfaceBorder,
    backgroundColor: Colors.surfaceElevated,
    alignItems: 'center',
    justifyContent: 'center',
  },
  otpBoxActive: {
    borderColor: Colors.primary,
  },
  otpBoxFilled: {
    borderColor: Colors.primary,
    backgroundColor: `${Colors.primary}18`,
  },
  otpChar: {
    fontSize: Typography.xl,
    fontWeight: Typography.bold,
    color: Colors.textPrimary,
  },
  cta: { marginTop: Spacing.sm },
  resend: {
    textAlign: 'center',
    fontSize: Typography.sm,
    color: Colors.primary,
    fontWeight: Typography.medium,
  },
  resendDisabled: {
    color: Colors.textMuted,
  },
});
