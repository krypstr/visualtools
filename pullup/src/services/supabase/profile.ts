import { supabase } from './client';
import type { UserProfile, CityId, VibeId } from '../../types/models';
import type { ApiResponse } from '../../types/api';

export async function createProfile(params: {
  userId: string;
  anonymousHandle: string;
  handleEmoji: string;
  vibes: VibeId[];
  interestTags: string[];
  cityId: CityId;
  phoneHash: string;
}): Promise<ApiResponse<UserProfile>> {
  const now = new Date().toISOString();
  const profile = {
    id: params.userId,
    anonymous_handle: params.anonymousHandle,
    handle_emoji: params.handleEmoji,
    vibes: params.vibes,
    interest_tags: params.interestTags,
    city_id: params.cityId,
    phone_hash: params.phoneHash,
    subscription: 'free',
    status: 'active',
    report_count: 0,
    created_at: now,
    last_active_at: now,
    location: {
      city_id: params.cityId,
      geohash: '',
      last_seen_at: now,
    },
  };

  const { data, error } = await supabase.from('profiles').insert(profile).select().single();

  if (error) return { data: null, error: error.message };
  return { data: mapDbProfile(data), error: null };
}

export async function fetchProfile(userId: string): Promise<ApiResponse<UserProfile>> {
  const { data, error } = await supabase
    .from('profiles')
    .select('*')
    .eq('id', userId)
    .single();

  if (error) return { data: null, error: error.message };
  return { data: mapDbProfile(data), error: null };
}

export async function updateProfile(
  userId: string,
  updates: Partial<{ vibes: VibeId[]; interestTags: string[]; anonymousHandle: string }>,
): Promise<ApiResponse<UserProfile>> {
  const dbUpdates: Record<string, unknown> = {};
  if (updates.vibes) dbUpdates.vibes = updates.vibes;
  if (updates.interestTags) dbUpdates.interest_tags = updates.interestTags;
  if (updates.anonymousHandle) dbUpdates.anonymous_handle = updates.anonymousHandle;

  const { data, error } = await supabase
    .from('profiles')
    .update(dbUpdates)
    .eq('id', userId)
    .select()
    .single();

  if (error) return { data: null, error: error.message };
  return { data: mapDbProfile(data), error: null };
}

// Maps snake_case DB columns to camelCase TypeScript interface
function mapDbProfile(row: Record<string, unknown>): UserProfile {
  return {
    id: row.id as string,
    anonymousHandle: row.anonymous_handle as string,
    handleEmoji: row.handle_emoji as string,
    vibes: row.vibes as VibeId[],
    interestTags: row.interest_tags as string[],
    subscription: row.subscription as 'free' | 'premium',
    createdAt: row.created_at as string,
    lastActiveAt: row.last_active_at as string,
    status: row.status as 'active' | 'suspended' | 'deleted',
    reportCount: row.report_count as number,
    phoneHash: row.phone_hash as string,
    location: row.location as UserProfile['location'],
  };
}
