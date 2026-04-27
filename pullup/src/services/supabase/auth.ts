import { supabase } from './client';
import type { ApiResponse } from '../../types/api';

export async function requestOTP(phone: string): Promise<ApiResponse<null>> {
  const { error } = await supabase.auth.signInWithOtp({ phone });
  if (error) return { data: null, error: error.message };
  return { data: null, error: null };
}

export async function verifyOTP(
  phone: string,
  token: string,
): Promise<ApiResponse<{ userId: string; accessToken: string; refreshToken: string }>> {
  const { data, error } = await supabase.auth.verifyOtp({
    phone,
    token,
    type: 'sms',
  });

  if (error || !data.session) {
    return { data: null, error: error?.message ?? 'Verification failed' };
  }

  return {
    data: {
      userId: data.session.user.id,
      accessToken: data.session.access_token,
      refreshToken: data.session.refresh_token,
    },
    error: null,
  };
}

export async function signOut(): Promise<void> {
  await supabase.auth.signOut();
}

export async function getSession() {
  const { data } = await supabase.auth.getSession();
  return data.session;
}
